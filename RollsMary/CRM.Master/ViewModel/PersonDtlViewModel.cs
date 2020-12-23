using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Master.View;
using CRM.Share.Global.Constants;
using CRM.Share.Model;
using CRM.Share.ViewModel;
using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.BaseService;
using RollsMary.Base.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class PersonDtlViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcAgentVM != null) {
                __UcAgentVM.Cleanup();
            }
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PersonDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IMasterRepository __repository;
        private IBaseRepository __baseRepository;

        string _pattern = @"\+{1}([0-9]{1,3})-[0-9]*$\;?";
        string _pattern1 = "^[0-9]*$";
        private GetPersonAuth_MasterResult _oldPersonResult;
        private ObservableCollection<ImageExtension> ImageList = new ObservableCollection<ImageExtension>();
        #endregion private properties

        private ObservableCollection<Option> _personSpeakLangLst;
        public ObservableCollection<Option> PersonSpeakLangLst {
            get { return this._personSpeakLangLst; }
            set {
                Set(() => PersonSpeakLangLst, ref _personSpeakLangLst, value);
            }
        }
        private ObservableCollection<Option> _personTextLangLst;
        public ObservableCollection<Option> PersonTextLangLst {
            get { return this._personTextLangLst; }
            set {
                Set(() => PersonTextLangLst, ref _personTextLangLst, value);
            }
        }
        private ObservableCollection<Option> _personRoleLst;
        public ObservableCollection<Option> PersonRoleLst {
            get { return this._personRoleLst; }
            set {
                Set(() => PersonRoleLst, ref _personRoleLst, value);
            }
        }

        private ObservableCollection<Option> _personGenderList;
        public ObservableCollection<Option> PersonGenderList {
            get { return this._personGenderList; }
            set {
                Set(() => PersonGenderList, ref _personGenderList, value);

            }
        }

        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get {
                //Load when using control
                if (__ucUpdatedbyVM == null) {
                    __ucUpdatedbyVM = new UcUpdatedbyViewModel();
                }
                return __ucUpdatedbyVM;
            }
        }

        private ObservableCollection<Option> _personNationalityList;
        public ObservableCollection<Option> PersonNationalityList {
            get { return this._personNationalityList; }
            set {
                Set(() => PersonNationalityList, ref _personNationalityList, value);
            }
        }

        private Option __selectedNationality;
        public Option SelectedNationality {
            get {
                return __selectedNationality;
            }
            set {
                Set(() => SelectedNationality, ref __selectedNationality, value);
                if (PersonResultData != null) {
                    PersonResultData.wNationality = value != null ? value.Key : string.Empty;
                    Nationality = PersonResultData.wNationality;
                }
            }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private ObservableCollection<Option> __personStatusList;
        public ObservableCollection<Option> PersonStatusLst {
            get { return this.__personStatusList; }
            set {
                Set(() => PersonStatusLst, ref __personStatusList, value);
            }
        }
        private bool __isFirstLoadedPersonResultData = true;
        private GetPersonAuth_MasterResult _PersonResultData;
        public GetPersonAuth_MasterResult PersonResultData {
            get { return _PersonResultData; }
            set {

                if (_PersonResultData != null) {
                    _PersonResultData.PropertyChanged -= _PersonResultData_PropertyChanged;
                }
                Set(() => PersonResultData, ref _PersonResultData, value);

                if (_PersonResultData != null) {
                    _PersonResultData.PropertyChanged += _PersonResultData_PropertyChanged;
                }

            }
        }

        private void _PersonResultData_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (!__isFirstLoadedPersonResultData) {
                if (e.PropertyName == "wCName" || e.PropertyName == "wBirthdate") {
                    //OP#39426 黑名單增加提示條件
                    LoadBlackCheck();
                }
            }

        }

        private ObservableCollection<GetPersonTravelDoc_MasterResult> __PersonTravelDocLstData;
        public ObservableCollection<GetPersonTravelDoc_MasterResult> PersonTravelDocLstData {
            get { return __PersonTravelDocLstData; }
            set {

                Set(() => PersonTravelDocLstData, ref __PersonTravelDocLstData, value);
                if (__PersonTravelDocLstData != null && __PersonTravelDocLstData.Count() > 0) {
                    //OP#39426 黑名單增加提示條件
                    LoadBlackCheck();
                }
            }
        }

        private ObservableCollection<SetClientTravelDocInfoResult> __ClientTravelDocData;
        public ObservableCollection<SetClientTravelDocInfoResult> ClientTravelDocData {
            get { return __ClientTravelDocData; }
            set { Set(() => ClientTravelDocData, ref __ClientTravelDocData, value); }
        }

        private ObservableCollection<GetPersonRelationshipResult> __PersonRelationshipLstData;
        public ObservableCollection<GetPersonRelationshipResult> PersonRelationshipLstData {
            get { return __PersonRelationshipLstData; }
            set { Set(() => PersonRelationshipLstData, ref __PersonRelationshipLstData, value); }
        }

        private ObservableCollection<SetPersonRelationshipResult> __PersonRelationshipData;
        public ObservableCollection<SetPersonRelationshipResult> PersonRelationshipData {
            get { return __PersonRelationshipData; }
            set { Set(() => PersonRelationshipData, ref __PersonRelationshipData, value); }
        }

        private ObservableCollection<GetPersonPreferenceResult> __PersonPersonPreferenceLstData;
        public ObservableCollection<GetPersonPreferenceResult> PersonPersonPreferenceLstData {
            get { return __PersonPersonPreferenceLstData; }
            set { Set(() => PersonPersonPreferenceLstData, ref __PersonPersonPreferenceLstData, value); }
        }

        private ObservableCollection<SetPersonPreferenceResult> __PersonPreferenceResultData;
        public ObservableCollection<SetPersonPreferenceResult> PersonPreferenceResultData {
            get { return __PersonPreferenceResultData; }
            set { Set(() => PersonPreferenceResultData, ref __PersonPreferenceResultData, value); }
        }
        private ObservableCollection<GetPersonMemberCardResult> __CasinoCardLstData;
        public ObservableCollection<GetPersonMemberCardResult> CasinoCardLstData {
            get { return __CasinoCardLstData; }
            set { Set(() => CasinoCardLstData, ref __CasinoCardLstData, value); }
        }

        private ObservableCollection<SetPersonMemberCardResult> __CasinoCardData;
        public ObservableCollection<SetPersonMemberCardResult> CasinoCardData {
            get { return __CasinoCardData; }
            set { Set(() => CasinoCardData, ref __CasinoCardData, value); }
        }

        private string __wtxtTelBusiness;
        public string wtxtTelBusiness {
            get { return __wtxtTelBusiness; }
            set {
                if (string.IsNullOrEmpty(value) || Regex.IsMatch(value, _pattern) && value.TakeWhile(c => c == '+').Count() == 1) {
                    Set(() => wtxtTelBusiness, ref __wtxtTelBusiness, value);
                } else if (string.IsNullOrEmpty(value) || Regex.IsMatch(value, _pattern1)) {
                    CRM.Share.Helper.Utils.SetTelCountryCode(ref value);
                    Set(() => wtxtTelBusiness, ref __wtxtTelBusiness, value);
                } else {
                    ShowMessage(DialogType.Warning, Lang.msgErrIncorrectPhoneFormat);
                    Set(() => wtxtTelBusiness, ref __wtxtTelBusiness, "");
                }
            }
        }

        private string __wtxtTelHome;
        public string wtxtTelHome {
            get { return __wtxtTelHome; }
            set {
                if (string.IsNullOrEmpty(value) || Regex.IsMatch(value, _pattern) && value.TakeWhile(c => c == '+').Count() == 1) {
                    Set(() => wtxtTelHome, ref __wtxtTelHome, value);
                } else if (string.IsNullOrEmpty(value) || Regex.IsMatch(value, _pattern1)) {
                    CRM.Share.Helper.Utils.SetTelCountryCode(ref value);
                    Set(() => wtxtTelHome, ref __wtxtTelHome, value);
                } else {
                    ShowMessage(DialogType.Warning, Lang.msgErrIncorrectPhoneFormat);
                    Set(() => wtxtTelHome, ref __wtxtTelHome, "");
                }
            }
        }

        private string __wtxtTelOther;
        public string wtxtTelOther {
            get { return __wtxtTelOther; }
            set {
                if (string.IsNullOrEmpty(value) || Regex.IsMatch(value, _pattern) && value.TakeWhile(c => c == '+').Count() == 1) {
                    Set(() => wtxtTelOther, ref __wtxtTelOther, value);
                } else if (string.IsNullOrEmpty(value) || Regex.IsMatch(value, _pattern1)) {
                    CRM.Share.Helper.Utils.SetTelCountryCode(ref value);
                    Set(() => wtxtTelOther, ref __wtxtTelOther, value);
                } else {
                    ShowMessage(DialogType.Warning, Lang.msgErrIncorrectPhoneFormat);
                    Set(() => wtxtTelOther, ref __wtxtTelOther, "");
                }
            }
        }

        private bool __isClientSettingInfo;
        public bool IsClientSettingInfo {
            get { return __isClientSettingInfo; }
            set {
                Set(() => IsClientSettingInfo, ref __isClientSettingInfo, value);
            }
        }

        private bool __isActive;
        public bool IsActive {
            get { return __isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
        }

        private bool __isAgentEnabled;
        public bool IsAgentEnabled {
            get { return __isAgentEnabled; }
            set { Set(() => IsAgentEnabled, ref __isAgentEnabled, value); }
        }

        // 非授權人
        private bool __isNotAuth = true;
        public bool IsNotAuth {
            get { return __isNotAuth; }
            set { Set(() => IsNotAuth, ref __isNotAuth, value); }
        }

        public PersonDtlViewModel(IMasterRepository pRepository, IBaseRepository pBaseRepository) {
            __repository = pRepository;
            __baseRepository = pBaseRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PERSONDTL;
            ModuleTitle = "PERSONDTL";
            TitleName = Lang.typePERSONDTL_Core; ;
            IsClientSettingInfo = true;
            base.Set_ViewModel();
        }

        private UcAgentViewModel __UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd) { IncludeTerminate = "I" };
                    __UcAgentVM.wAgentCodeText = Lang.wAgentCodeIn;
                    __UcAgentVM.IsShowAgentRemark = false;
                    //__UcAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
                }
                return __UcAgentVM;
            }
        }

        private string __Nationality;
        public string Nationality {
            get { return __Nationality; }
            set {
                Set(() => Nationality, ref __Nationality, value);
            }
        }
        private string __nationalityName;
        public string NationalityName {
            get { return this.__nationalityName; }
            set {
                Set(() => NationalityName, ref __nationalityName, value);
            }
        }
        private bool __isUpdatingNationality;
        public bool IsUpdatingNationality {
            get {
                return __isUpdatingNationality;
            }
            set {
                Set(() => IsUpdatingNationality, ref __isUpdatingNationality, value);
            }
        }


        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            IsClientSettingInfo = true;
            PersonResultData = new GetPersonAuth_MasterResult();
            IsActive = true;
            this.IsAgentEnabled = true;
            LoadData();
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                //GetPersonAuth_MasterResult _personResult = (GetPersonAuth_MasterResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData as GetPersonAuth_MasterResult);
                GetPersonAuth_MasterResult data = new GetPersonAuth_MasterResult();
                if (ParamIn.bData != null)
                    RollsMary.Share.Utils.CopyClassProperties(ParamIn.bData, ref data);
                GetPersonAuth_MasterResult _personResult = (GetPersonAuth_MasterResult)RollsMary.Share.Utils.CloneObject(data);
                if (_personResult != null) {
                    if (_personResult.wStatus.Equals((char)Status.Terminate)) {
                        IsActive = false;
                        this.IsAgentEnabled = false;
                        Set_CommandEnable(CommandLst.ResetCommand, false);
                    }

                    this.IsNotAuth = _personResult.wIsAuth != "Y";

                    PersonResultData.RowID = _personResult.RowID;
                    //can edit or not
                    // Y --> can't edit
                    // N --> can edit
                    PersonResultData.wIsAuth = _personResult.wIsAuth;
                    PersonResultData.wRefRID = _personResult.wRefRID;
                    PersonResultData.wAgentCodeIn = _personResult.wAgentCodeIn;
                    PersonResultData.wCName = _personResult.wCName;
                    PersonResultData.wEName = _personResult.wEName;
                    PersonResultData.wNickname = _personResult.wNickname;
                    PersonResultData.wRole = _personResult.wRole?.Trim();
                    PersonResultData.wSpeakLangCd = _personResult.wSpeakLangCd;
                    PersonResultData.wWritenLangCd = _personResult.wWritenLangCd;
                    PersonResultData.wGender = _personResult.wGender;
                    PersonResultData.wBirthdate = _personResult.wBirthdate;
                    PersonResultData.wNationality = _personResult.wNationality;
                    IsUpdatingNationality = true;
                    Nationality = PersonResultData.wNationality;
                    if (!string.IsNullOrEmpty(PersonResultData.wNationality) && PersonNationalityList != null && PersonNationalityList.Count > 0) {
                        SelectedNationality = PersonNationalityList.Where(dl => dl.Key == PersonResultData.wNationality).FirstOrDefault();
                        Nationality = SelectedNationality?.Key;
                    }
                    PersonResultData.wProvince = _personResult.wProvince;
                    PersonResultData.wAddress = _personResult.wAddress;
                    //PersonResultData.wTelBusiness = _personResult.wTelBusiness;
                    wtxtTelBusiness = _personResult.wTelBusiness;
                    //PersonResultData.wTelHome = _personResult.wTelHome;
                    wtxtTelHome = _personResult.wTelHome;
                    //PersonResultData.wTelOther = _personResult.wTelOther;
                    wtxtTelOther = _personResult.wTelOther;
                    PersonResultData.wStatus = _personResult.wStatus;

                    UcUpdatedbyVM.wUpdByCName = _personResult.wUpdByCName;
                    UcUpdatedbyVM.wUpdDt = _personResult.wUpdDt;
                    UcUpdatedbyVM.wCreateDate = _personResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = _personResult.wCreatedByCName;

                    UcUpdatedbyVM.IsShow = true;
                }
                if (!string.IsNullOrEmpty(PersonResultData.wAgentCodeIn)) {
                    GetAgentAuthList_ByAgentCodeInForPassengerRp objDetails = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = PersonResultData.wAgentCodeIn, pwType = "", pwStatus = ' ', bIp = LoginInfo.wCurrentIp });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                        UcAgentVM.IncludeTerminate = "Y";
                        UcAgentVM.wAgentCodeIn = objDetails.wLst[0].wAgentCodeIn;
                        UcAgentVM.IncludeTerminate = string.Empty;
                    }
                }
                LoadPersonTravelDocData(PersonResultData.RowID);
                LoadPersonMemberCardInfoSetting(PersonResultData.RowID);
                LoadPersonPreferenceInfoSetting(PersonResultData.RowID);
                LoadPersonRelationshipInfoSetting(PersonResultData.RowID);
                KeepOldValues();
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                PersonTravelDocLstData = new ObservableCollection<GetPersonTravelDoc_MasterResult>();
                CasinoCardLstData = new ObservableCollection<GetPersonMemberCardResult>();
                PersonPersonPreferenceLstData = new ObservableCollection<GetPersonPreferenceResult>();
                PersonRelationshipLstData = new ObservableCollection<GetPersonRelationshipResult>();
                UcUpdatedbyVM.IsShow = false;
                wtxtTelBusiness = wtxtTelHome = wtxtTelOther = Nationality = string.Empty;

                if (ParamIn?.bPageActionType?.ToString() == "UcPassengerInfoView") {
                    PersonResultData.wAgentCodeIn = ParamIn.bAgentCodeIn;
                    this.IsAgentEnabled = false;
                }

                if (!string.IsNullOrEmpty(PersonResultData.wAgentCodeIn)) {
                    GetAgentAuthList_ByAgentCodeInForPassengerRp objDetails = __repository.GetAgentAuthList_ByAgentCodeInForPassenger(new GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = PersonResultData.wAgentCodeIn, pwType = "", pwStatus = 'A', bIp = LoginInfo.wCurrentIp });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                        UcAgentVM.wAgentCodeIn = objDetails.wLst[0].wAgentCodeIn;
                    }
                }
                PersonResultData.wRole = "CLNT";
                PersonResultData.wStatus = 'A';
                KeepOldValues();
            }
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(PersonResultData.wStatus.ToString(), "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(PersonResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));

            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            PersonResultData = new GetPersonAuth_MasterResult();
            base.Run_ResetCommand();
        }
        #endregion

        #region Validation
        private bool ValidationPerson() {
            //國籍
            if (SelectedNationality == null) {
                if (!string.IsNullOrWhiteSpace(NationalityName) && PersonNationalityList != null && PersonNationalityList.Count > 0) {
                    if (PersonNationalityList.Where(obj => obj.Title == NationalityName).ToList().Count == 0) {
                        NationalityName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wNationality)));
                        return false;
                    } else {
                        SelectedNationality = PersonNationalityList.Where(dl => dl.Title == NationalityName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(NationalityName) && (PersonNationalityList == null || PersonNationalityList.Count == 0)) {
                    NationalityName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wNationality)));
                    return false;
                }
            }
            if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn) || UcAgentVM.wAgentCodeIn.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wPerson, " " + Lang.wAgentCodeIn)));
                return false;
            } else if (string.IsNullOrEmpty(PersonResultData.wCName) || PersonResultData.wCName.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wPerson, " " + Lang.wCName)));
                return false;
            } else if (string.IsNullOrEmpty(PersonResultData.wRole) || PersonResultData.wRole.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wPerson, " " + Lang.wRole)));
                return false;
            } else if (PersonResultData.wStatus == '\0' || PersonResultData.wStatus == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wPerson, " " + Lang.wStatus)));
                return false;
            } else if (PersonResultData.wGender == '\0' || PersonResultData.wGender == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wPerson, " " + Lang.wGender)));
                return false;
            } else if (PersonResultData.wBirthdate.HasValue && PersonResultData.wBirthdate.Value.Date > DateTime.Now.Date) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wPerson, " " + Lang.msg_DateOfBirth)));
                return false;
            }
            return true;
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {

            if (!ValidationPerson()) {
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                PersonData();
                PersonResultData.wAgentCodeIn = UcAgentVM.wAgentCodeIn;

                if (!IsClientSettingInfo) {
                    List<SetPersonResult> list = new List<SetPersonResult>();
                    list.Add(
                         new SetPersonResult {
                             RowID = PersonResultData.RowID,
                             wAgentCodeIn = PersonResultData.wAgentCodeIn,
                             wCName = PersonResultData.wCName,
                             wEName = PersonResultData.wEName,
                             wNickname = PersonResultData.wNickname,
                             wRole = PersonResultData.wRole,
                             wSpeakLangCd = PersonResultData.wSpeakLangCd,
                             wWritenLangCd = PersonResultData.wWritenLangCd,
                             wGender = PersonResultData.wGender ?? ' ',
                             wBirthdate = PersonResultData.wBirthdate,
                             wNationality = SelectedNationality == null ? string.Empty : SelectedNationality.Key,
                             wProvince = PersonResultData.wProvince,
                             wAddress = PersonResultData.wAddress,
                             wTelBusiness = wtxtTelBusiness,
                             wTelHome = wtxtTelHome,
                             wTelOther = wtxtTelOther,
                             wStatus = PersonResultData.wStatus,
                             wUpdBy = base.UpdateUserRid ?? 0,
                             wUpdDt = RollsMary.Share.Utils.Now,
                         });

                    SetPersonRt rt = new SetPersonRt();
                    rt.bIp = LoginInfo.wCurrentIp;
                    rt.pLst = list.ToArray();
                    rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                    rt.bMainCompNo = LoginInfo.wCompMainNo;
                    __repository.SetPerson(rt, ParamIn.bActionType);
                    Run_CloseCommand();
                } else if (IsClientSettingInfo) {

                    if (PersonResultData == null)
                        return;

                    ActionClientSettingSubRt ActionClientSetting = new ActionClientSettingSubRt();
                    ActionClientSetting.pClientInfoResult = SetClienInfo();

                    SetClienTravelDocInfoSetting();
                    ActionClientSetting.pClientTravelDocInfoResult = ClientTravelDocData.ToArray();

                    SetPersonMemberCardInfoSetting();
                    ActionClientSetting.pPersonMemberCardResult = CasinoCardData.ToArray();

                    SetPersonPreferenceInfoSetting();
                    ActionClientSetting.pPersonPreferenceResult = PersonPreferenceResultData.ToArray();

                    SetPersonRelationshipInfoSetting();
                    ActionClientSetting.pPersonRelationshipResult = PersonRelationshipData.ToArray();

                    ActionClientSettingRt _rt = new ActionClientSettingRt();
                    _rt.bIp = LoginInfo.wCurrentIp;
                    _rt.pResult = ActionClientSetting;
                    _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                    _rt.bMainCompNo = LoginInfo.wCompMainNo;

                    ActionClientSettingRp _rp = __repository.ActionClientSettings(_rt, ParamIn.bActionType);
                    if (!_rp.msg.Equals("OK")) {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "ActionClientSettings Details", ParamIn.bActionType.ToString(), _rp.msg));
                    } else {
                        if (_rp.wPersonRowID > 0) {//For Insert case need to update the bookingid values, while updating it is not required
                            ActionClientSetting.pClientInfoResult.RowID = _rp.wPersonRowID;
                            PersonResultData.RowID = _rp.wPersonRowID;
                        }
                        LoadPersonTravelDocData(PersonResultData.RowID, true);
                        ParamIn.bActionType = ActionType.UPDATE;
                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                        KeepOldValues();
                        IsDirty = false;
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Person ", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = ComparePersonDtl();
            }

            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }
        #endregion

        #region DeleteCommand
        public override void Run_DelCommand() {
            try {
                GetPersonAuth_MasterResult result = _oldPersonResult;
                List<SetPersonResult> list = new List<SetPersonResult>();
                list.Add(
                    new SetPersonResult {
                        RowID = result.RowID,
                        wStatus = 'A',
                        wGender = 'M',
                        wUpdBy = (long)LoginInfo.wUserRid,
                    });
                SetPersonRt rt = new SetPersonRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                __repository.SetPerson(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Person Delete", ex.Message));
            }

            base.Run_DelCommand();
            base.Run_CloseCommand();
        }
        #endregion

        #endregion

        #region PersonMemberCard/casinoCard_Command
        #region AddcasinoCard
        private ICommand _addPersonMemberCard;
        public ICommand AddPersonMemberCard {
            get {
                if (_addPersonMemberCard == null) {
                    _addPersonMemberCard = new RelayCommand<object>((param) => AddPersonMemberCardData(param));
                }
                return _addPersonMemberCard;
            }
        }

        private void AddPersonMemberCardData(object pRecord) {
            //要先存儲客戶資料在填寫grid的資料，否則會造成重複客戶
            //PersonResultData.RowID = await this.AddPersonAsync(this.PersonResultData);

            if (PersonResultData.RowID > 0) {
                if (!ValidationPerson()) {
                    return;
                }

                GetPersonMemberCardResult result = new GetPersonMemberCardResult();
                if (PersonResultData != null) {
                    result.wPersonCName = PersonResultData.wCName;
                    result.wPersonRID = PersonResultData.RowID;
                }

                ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.CASINOCARDDTL };
                bool isNew = CreatePopup(typeof(CasinoCardDtlView), "", _param, true, ActionType.INSERT);
                if (isNew)
                    IsDirty = true;
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveClientDetailsFirst);
                return;
            }
            base.Run_AddCommand();
        }
        #endregion

        #region EditCommand
        private ICommand _editCasinoCard;
        public ICommand editCasinoCard {
            get {
                if (_editCasinoCard == null) {
                    _editCasinoCard = new RelayCommand<object>((param) => EditCasinoCardInfo(param));
                }
                return _editCasinoCard;
            }
        }

        private void EditCasinoCardInfo(object pRecord) {

            if (!ValidationPerson()) {
                return;
            }

            GetPersonMemberCardResult result = pRecord as GetPersonMemberCardResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.CASINOCARDDTL };

            if (PersonResultData != null) {
                result.wPersonCName = PersonResultData.wCName;
            }

            bool isNew = CreatePopup(typeof(CasinoCardDtlView), "", _param, true, ActionType.UPDATE);
            if (isNew)
                IsDirty = true;
        }
        #endregion

        #region removeCommand
        private ICommand _removeCasinoCard;
        public ICommand removeCasinoCard {
            get {
                if (_removeCasinoCard == null)
                    _removeCasinoCard = new RelayCommand<object>((param) => RemoveCasinoCard(param));
                return _removeCasinoCard;
            }
        }

        private void RemoveCasinoCard(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "PERSONCASINOCARDDTL");
            }
        }

        private void OnDeleteCasinoCardData(GetPersonMemberCardResult pRecord) {
            IsBusy = true;
            try {
                GetPersonMemberCardResult result = pRecord;
                CasinoCardLstData.Remove(result);
                result.wStatus = 'T';
                string[] pWtatueName = StatusLst == null ? null : StatusLst.FirstOrDefault(x => x.Key == result.wStatus.ToString()).Title.Split('-');
                result.wStatusName = pWtatueName == null && pWtatueName.Length < 1 ? "Active" : pWtatueName[1];
                CasinoCardLstData.Add(result);
                IsDirty = true;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "CasinoCard Delete", ex.Message));
            } finally {
                IsBusy = false;
            }
        }
        #endregion
        #endregion

        #region PersonRelationship

        #region AddCoomand
        private ICommand _addPersonRelationship;
        public ICommand AddPersonRelationship {
            get {
                if (_addPersonRelationship == null) {
                    _addPersonRelationship = new RelayCommand<object>((param) => AddPersonRelationshipData(param));
                }
                return _addPersonRelationship;
            }
        }

        private void AddPersonRelationshipData(object pRecord) {
            //要先存儲客戶資料在填寫grid的資料，否則會造成重複客戶
            //PersonResultData.RowID = await this.AddPersonAsync(this.PersonResultData);

            if (PersonResultData.RowID > 0) {
                if (!ValidationPerson()) {
                    return;
                }
                GetPersonRelationshipResult result = new GetPersonRelationshipResult();

                if (IsClientSettingInfo && PersonResultData != null) {
                    result.wPersonCName = PersonResultData.wCName;
                    result.wPersonRid = PersonResultData.RowID;
                }

                ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.RELATIONSHIPDTL };
                bool isNew = CreatePopup(typeof(RelationShipDtlView), "", _param, true, ActionType.INSERT);
                if (isNew)
                    IsDirty = true;
                base.Run_AddCommand();
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveClientDetailsFirst);
                return;
            }
        }
        #endregion

        #region editCommand
        private ICommand _editPersonRelationship;
        public ICommand editPersonRelationship {
            get {
                if (_editPersonRelationship == null) {
                    _editPersonRelationship = new RelayCommand<object>((param) => EditPersonRelationship(param));
                }
                return _editPersonRelationship;
            }
        }
        private void EditPersonRelationship(object pRecord) {
            if (!ValidationPerson()) {
                return;
            }
            GetPersonRelationshipResult result = pRecord as GetPersonRelationshipResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.RELATIONSHIPDTL };

            bool isNew = CreatePopup(typeof(RelationShipDtlView), "", _param, true, ActionType.UPDATE);

            //if (_param.bData != null && _param.bData is GetPersonRelationshipResult) {
            //    GetPersonRelationshipResult _result = (GetPersonRelationshipResult)_param.bData;
            //    result.wRemark = _result.wRemark;
            //    result.wRelationType = _result.wRelationType;
            //    result.wRelationTypeName = _result.wRelationTypeName;

            //}
            //if (_param.bData != null && _param.bData is GetPersonRelationshipResult) {
            //    GetPersonRelationshipResult _rtnResult = _param.bData as GetPersonRelationshipResult;
            //    result.wRefRID = _rtnResult.wRefRID;
            //}
            if (isNew)
                IsDirty = true;
        }
        #endregion

        #region removeCommand
        private ICommand _removePersonRelationship;
        public ICommand removePersonRelationship {
            get {
                if (_removePersonRelationship == null)
                    _removePersonRelationship = new RelayCommand<object>((param) => RemovePersonRelationship(param));
                return _removePersonRelationship;
            }
        }

        private void RemovePersonRelationship(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "RELATIONSHIPDTL");
            }
        }

        private void OnDeletePersonRelationshipData(GetPersonRelationshipResult pRecord) {
            IsBusy = true;
            try {
                GetPersonRelationshipResult result = pRecord;
                PersonRelationshipLstData.Remove(result);
                result.wStatus = 'T';
                PersonRelationshipLstData.Add(result);
                IsDirty = true;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "PersonRelationship Delete", ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case "PERSONTRAVELDOCDTL":
                    OnDeletePersonTravelDocData(pParam.bData as GetPersonTravelDoc_MasterResult);
                    break;
                case "CASINOCARDLST":
                    OnDeleteCasinoCardData(pParam.bData as GetPersonMemberCardResult);
                    break;
                case "RELATIONSHIPDTL":
                    OnDeletePersonRelationshipData(pParam.bData as GetPersonRelationshipResult);
                    break;
                case "PREFERENCETYPEDTL":
                    OnDeletePersonPreferenceData(pParam.bData as GetPersonPreferenceResult);
                    break;
            }
        }
        #endregion

        #endregion

        #region PersonPreference
        #region AddCoomand
        private ICommand _addPersonPreference;
        public ICommand AddPersonPreference {
            get {
                if (_addPersonPreference == null) {
                    _addPersonPreference = new RelayCommand<object>((param) => AddPersonPreferenceData(param));
                }
                return _addPersonPreference;
            }
        }

        private void AddPersonPreferenceData(object pRecord) {
            //要先存儲客戶資料在填寫grid的資料，否則會造成重複客戶
            //PersonResultData.RowID = await this.AddPersonAsync(this.PersonResultData);

            if (PersonResultData.RowID > 0) {
                if (!ValidationPerson()) {
                    return;
                }

                GetPersonPreferenceResult result = new GetPersonPreferenceResult();
                if (IsClientSettingInfo && PersonResultData != null) {
                    result.wPersonCName = PersonResultData.wCName;
                    result.wPersonRid = PersonResultData.RowID;
                }

                ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.PREFERENCETYPEDTL };
                bool isNew = CreatePopup(typeof(PreferenceTypeDtlView), "", _param, true, ActionType.INSERT);
                if (isNew)
                    IsDirty = true;
                base.Run_AddCommand();
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveClientDetailsFirst);
                return;
            }
        }
        #endregion


        #region editCommand
        private ICommand _editPersonPreference;
        public ICommand editPersonPreference {
            get {
                if (_editPersonPreference == null) {
                    _editPersonPreference = new RelayCommand<object>((param) => EditPersonPreference(param));
                }
                return _editPersonPreference;
            }
        }
        private void EditPersonPreference(object pRecord) {
            if (!ValidationPerson()) {
                return;
            }
            GetPersonPreferenceResult result = pRecord as GetPersonPreferenceResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.PREFERENCETYPEDTL };

            if (IsClientSettingInfo && PersonResultData != null) {
                result.wPersonCName = PersonResultData.wCName;
                _param.bPageActionType = "ClientSettingPageGridList";
            }

            bool isNew = CreatePopup(typeof(PreferenceTypeDtlView), "", _param, true, ActionType.UPDATE);
            if (isNew)
                IsDirty = true;
        }
        #endregion

        #region removeCommand
        private ICommand _removePersonPreference;
        public ICommand removePersonPreference {
            get {
                if (_removePersonPreference == null)
                    _removePersonPreference = new RelayCommand<object>((param) => RemovePersonPreference(param));
                return _removePersonPreference;
            }
        }

        private void RemovePersonPreference(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "PREFERENCETYPEDTL");
            }
        }

        private void OnDeletePersonPreferenceData(GetPersonPreferenceResult pRecord) {
            IsBusy = true;
            try {
                GetPersonPreferenceResult result = pRecord;
                PersonPersonPreferenceLstData.Remove(result);
                IsDirty = true;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "PersonPreference Delete", ex.Message));
            } finally {
                IsBusy = false;
            }
        }
        #endregion

        #endregion

        #region PersonTravelDoc_Command

        #region AddCoomand
        private ICommand _addPersonTravelDoc;
        public ICommand AddPersonTravelDoc {
            get {
                if (_addPersonTravelDoc == null) {
                    _addPersonTravelDoc = new RelayCommand<object>((param) => AddPersonTravelDocData(param));
                }
                return _addPersonTravelDoc;
            }
        }

        private void AddPersonTravelDocData(object pRecord) {
            //GetPersonTravelDocResult result = pRecord as GetPersonTravelDocResult;
            //要先存儲客戶資料在填寫grid的資料，否則會造成重複客戶
            //PersonResultData.RowID = await this.AddPersonAsync(this.PersonResultData);

            if (PersonResultData.RowID > 0) {
                if (!ValidationPerson()) {
                    return;
                }

                GetPersonTravelDoc_MasterResult result = new GetPersonTravelDoc_MasterResult();
                if (PersonResultData != null) {
                    result.wCName = PersonResultData.wCName;
                    result.wEName = PersonResultData.wEName;
                    result.wAgentCodeIn = PersonResultData.wAgentCodeIn;
                    result.wPersonRID = PersonResultData.RowID;
                    result.wRefRID = long.Parse(DateTime.Now.ToString("yyyyMMddHHmmss"));//新增客戶並且同時上傳多張圖片的時候用到 
                }
                ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.PERSONTRAVELDOCDTL };
                _param.bPageActionType = "ClientSettingPageGridList";
                _param.bType = "PersonTravelDoc";
                bool isNew = CreatePopup(typeof(PersonTravelDocDtlView), "", _param, true, ActionType.INSERT);
                if (isNew)
                    IsDirty = true;
                //LoadPersonTravelDocData();
                //点击了保存按钮
                if (_param.bPageActionType.ToString() != "ClientSettingPageGridList") {
                    ObservableCollection<ImageExtension> pImageLst = (ObservableCollection<ImageExtension>)_param.bPageActionType;
                    //ImageList.Where(m => m.wRefRID == result.RowID).ToList().ForEach(x => { ImageList.Remove(x); });
                    //新增旅遊證件的時候 由於旅遊證件的ID=0 所以設定用圖片的wTmpRID=證件的wRefRiD 進行關聯
                    ImageList.Where(m => m.wTmpRID == result.wRefRID).ToList().ForEach(x => { ImageList.Remove(x); });
                    foreach (var p in pImageLst) {
                        ImageList.Add(p);
                    }
                }

            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveClientDetailsFirst);
                return;
            }
            base.Run_AddCommand();
        }
        #endregion

        #region editCommand
        private ICommand _editPersonTravelDoc;
        public ICommand editPersonTravelDoc {
            get {
                if (_editPersonTravelDoc == null) {
                    _editPersonTravelDoc = new RelayCommand<object>((param) => EditPersonTravelDoc(param));
                }
                return _editPersonTravelDoc;
            }
        }

        private void EditPersonTravelDoc(object pRecord) {
            if (!ValidationPerson()) {
                return;
            }
            GetPersonTravelDoc_MasterResult result = pRecord as GetPersonTravelDoc_MasterResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.PERSONTRAVELDOCDTL };

            if (IsClientSettingInfo && PersonResultData != null) {
                result.wCName = PersonResultData.wCName;
                result.wEName = PersonResultData.wEName;
                // result.RowID<=0 說明是客戶證件 還沒保存的 此時用圖片的wTmpRID和證件的wRefRID 進行關聯
                _param.bPageActionType = result.RowID > 0 ? ImageList.Where(m => m.wRefRID == result.RowID).ToList() : ImageList.Where(m => m.wTmpRID == result.wRefRID).ToList();
            }
            _param.bType = "PersonTravelDoc";
            bool isNew = CreatePopup(typeof(PersonTravelDocDtlView), "", _param, true, ActionType.UPDATE);
            if (isNew)
                IsDirty = true;
            //LoadPersonTravelDocData();
            //点击了保存按钮
            if (isNew) {
                ObservableCollection<ImageExtension> pImageLst = (ObservableCollection<ImageExtension>)_param.bPageActionType;
                ImageList.Where(m => m.wRefRID == result.RowID).ToList().ForEach(x => { ImageList.Remove(x); });
                foreach (var p in pImageLst) {
                    ImageList.Add(p);
                }
            }
        }
        #endregion

        #region removeCommand
        private ICommand _removePersonTravelDoc;
        public ICommand removePersonTravelDoc {
            get {
                if (_removePersonTravelDoc == null)
                    _removePersonTravelDoc = new RelayCommand<object>((param) => RemovePersonTravelDoc(param));
                return _removePersonTravelDoc;
            }
        }

        private void RemovePersonTravelDoc(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "PERSONTRAVELDOCDTL");
            }
            //LoadPersonTravelDocData();
        }

        private void OnDeletePersonTravelDocData(GetPersonTravelDoc_MasterResult pRecord) {
            IsBusy = true;
            try {
                GetPersonTravelDoc_MasterResult result = pRecord;
                PersonTravelDocLstData.Remove(result);
                result.wStatus = 'T';
                PersonTravelDocLstData.Add(result);
                IsDirty = true;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "PersonTravelDoc Delete", ex.Message));
            } finally {
                IsBusy = false;
            }
            if (PersonTravelDocLstData != null && PersonTravelDocLstData.Count() > 0) {
                LoadBlackCheck();
            }
        }

        #endregion

        #endregion

        private void KeepOldValues() {
            _oldPersonResult = (GetPersonAuth_MasterResult)RollsMary.Share.Utils.CloneObject(PersonResultData);
            if (_oldPersonResult == null)
                _oldPersonResult = new GetPersonAuth_MasterResult();
            _oldPersonResult.wNationality = SelectedNationality == null ? string.Empty : SelectedNationality.Key;
            _oldPersonResult.wProvince = PersonResultData.wProvince;
            _oldPersonResult.wAddress = PersonResultData.wAddress;
            _oldPersonResult.wTelBusiness = wtxtTelBusiness;
            _oldPersonResult.wTelHome = wtxtTelHome;
            _oldPersonResult.wTelOther = wtxtTelOther;
            _oldPersonResult.wRole = PersonResultData.wRole;
            _oldPersonResult.wStatus = PersonResultData.wStatus;
            _oldPersonResult.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
            IsDirty = false;
        }
        private bool ComparePersonDtl() {
            if (PersonResultData.wAddress != _oldPersonResult.wAddress)
                return true;
            else if (UcAgentVM.wAgentCodeIn != _oldPersonResult.wAgentCodeIn)
                return true;
            else if (PersonResultData.wBirthdate != _oldPersonResult.wBirthdate)
                return true;
            else if (PersonResultData.wCName != _oldPersonResult.wCName)
                return true;
            else if (PersonResultData.wEName != _oldPersonResult.wEName)
                return true;
            else if (PersonResultData.wGender != _oldPersonResult.wGender)
                return true;
            else if (!string.IsNullOrEmpty(Nationality) && Nationality != _oldPersonResult.wNationality)
                return true;
            else if (PersonResultData.wNickname != _oldPersonResult.wNickname)
                return true;
            else if (PersonResultData.wProvince != _oldPersonResult.wProvince)
                return true;
            else if (PersonResultData.wSpeakLangCd != _oldPersonResult.wSpeakLangCd)
                return true;
            else if (PersonResultData.wStatus != _oldPersonResult.wStatus)
                return true;
            else if (wtxtTelBusiness != _oldPersonResult.wTelBusiness)
                return true;
            else if (wtxtTelHome != _oldPersonResult.wTelHome)
                return true;
            else if (wtxtTelOther != _oldPersonResult.wTelOther)
                return true;
            else if (PersonResultData.wWritenLangCd != _oldPersonResult.wWritenLangCd)
                return true;

            return false;
        }

        private char CurrentLineGrp {
            get { return Convert.ToChar(string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp); }
        }

        private void LoadData() {
            IsBusy = true;
            try {
                PersonSpeakLangLst = Helper.Utils.GetLookupList("SPEAK_LANG");
                PersonTextLangLst = Helper.Utils.GetLookupList("TEXT_LANG", false);
                PersonRoleLst = Helper.Utils.GetLookupList("PERSON_ROLE", false);
                StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");
                ObservableCollection<Option> personGenderList = new ObservableCollection<Option>();
                personGenderList.Add(new Option { Title = string.Empty, Key = "" });
                personGenderList.Add(new Option { Title = "Male", Key = "M" });
                personGenderList.Add(new Option { Title = "Female", Key = "F" });
                PersonGenderList = personGenderList;

                PersonNationalityList = new ObservableCollection<Option>(Helper.Utils.GetLookupList("REGION", false).OrderBy(i => i.Title));

                ObservableCollection<Option> _personStatusList = new ObservableCollection<Option>();
                _personStatusList.Add(new Option { Title = string.Empty, Key = "" });

                foreach (Option result in CRMStatusOptionLst.Options)
                    _personStatusList.Add(new Option { Title = result.Title, Key = result.Key.ToString() });
                PersonStatusLst = _personStatusList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void SetDefaultCountryCode() {
            wtxtTelBusiness = "+853";
            wtxtTelHome = "+853";
            wtxtTelOther = "+853";
        }

        private void SetTelCountryCode(ref string strTelNumber) {
            if (!string.IsNullOrEmpty(strTelNumber)) {
                strTelNumber = strTelNumber.Trim();

                if (!(strTelNumber.IndexOf("+", 0) >= 0)) {
                    strTelNumber = "+" + strTelNumber;
                }

                if ((strTelNumber.Length > 3) && !(strTelNumber.IndexOf("-", 0) >= 0)) {
                    strTelNumber = strTelNumber.Substring(0, 4) + "-" + strTelNumber.Substring(4);
                }
            }
        }
        private void PersonData() {
            if (PersonResultData.wEName == null)
                PersonResultData.wEName = "";
            if (PersonResultData.wNickname == null)
                PersonResultData.wNickname = "";
            if (PersonResultData.wRole == null)
                PersonResultData.wRole = "";
            if (PersonResultData.wSpeakLangCd == null)
                PersonResultData.wSpeakLangCd = "";
            if (PersonResultData.wWritenLangCd == null)
                PersonResultData.wWritenLangCd = "";
            if (PersonResultData.wNationality == null || SelectedNationality == null)
                PersonResultData.wNationality = Nationality = "";
            if (PersonResultData.wProvince == null)
                PersonResultData.wProvince = "";
            if (PersonResultData.wAddress == null)
                PersonResultData.wAddress = "";
            /*
            if (PersonResultData.wTelHome == null)
                PersonResultData.wTelHome = "";
            if (PersonResultData.wTelOther == null)
                PersonResultData.wTelOther = "";
            if (PersonResultData.wTelBusiness == null)
                PersonResultData.wTelBusiness = "";
            */

            if (wtxtTelBusiness == null)
                wtxtTelBusiness = "";
            if (wtxtTelHome == null)
                wtxtTelHome = "";
            if (wtxtTelOther == null)
                wtxtTelOther = "";
        }

        private SetClientInfoResult SetClienInfo() {

            if (PersonResultData == null)
                PersonResultData = new GetPersonAuth_MasterResult();

            SetClientInfoResult result = new SetClientInfoResult {
                RowID = PersonResultData.RowID,
                wAgentCodeIn = PersonResultData.wAgentCodeIn,
                wCName = PersonResultData.wCName,
                wEName = PersonResultData.wEName,
                wNickname = PersonResultData.wNickname,
                wRole = PersonResultData.wRole,
                wSpeakLangCd = PersonResultData.wSpeakLangCd,
                wWritenLangCd = PersonResultData.wWritenLangCd,
                wGender = PersonResultData.wGender ?? ' ',
                wBirthdate = PersonResultData.wBirthdate,
                wNationality = SelectedNationality == null ? string.Empty : SelectedNationality.Key,//如果沒選中國籍的話要設置為空
                wProvince = PersonResultData.wProvince,
                wAddress = PersonResultData.wAddress,
                wTelBusiness = wtxtTelBusiness,
                wTelHome = wtxtTelHome,
                wTelOther = wtxtTelOther,
                wStatus = PersonResultData.wStatus,
                wUpdBy = (long)LoginInfo.wUserRid,
                wUpdDt = RollsMary.Share.Utils.Now,
            };

            return result;
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtn != null) {

                if (string.Equals(pFunctionCd, ViewModelCode.PERSONTRAVELDOCDTL)) {
                    AddPersonTravelLstData(pRtn);
                } else if (string.Equals(pFunctionCd, ViewModelCode.PERSONCASINOCARDDTL)) {
                    AddMemeberCard(pRtn);
                } else if (string.Equals(pFunctionCd, ViewModelCode.RELATIONSHIPDTL)) {
                    AddPersonRelationships(pRtn);
                } else if (string.Equals(pFunctionCd, ViewModelCode.PREFERENCETYPEDTL)) {
                    AddPersonPreferences(pRtn);
                }
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        #region PersonTravelDocInfo
        private void AddPersonTravelLstData(ModelBase pRtn) {

            if (PersonTravelDocLstData == null)
                PersonTravelDocLstData = new ObservableCollection<GetPersonTravelDoc_MasterResult>();

            if (PersonTravelDocLstData != null)
                if (pRtn.bActionType == ActionType.INSERT) {
                    GetPersonTravelDoc_MasterResult _personTravelDocResult = pRtn.bData as GetPersonTravelDoc_MasterResult;
                    _personTravelDocResult.wCreatedByCName = LoginInfo.wUserId;
                    _personTravelDocResult.wUpdByCName = LoginInfo.wUserId;
                    _personTravelDocResult.wCrtDt = RollsMary.Share.Utils.Now;
                    _personTravelDocResult.wUpdDt = RollsMary.Share.Utils.Now;
                    _personTravelDocResult.wCrtBy = LoginInfo.wUserRid.GetValueOrDefault();
                    _personTravelDocResult.wUpdBy = LoginInfo.wUserRid.GetValueOrDefault();
                    PersonTravelDocLstData.Add(_personTravelDocResult);
                    IsDirty = true;
                } else if (pRtn.bActionType == ActionType.UPDATE) {
                    GetPersonTravelDoc_MasterResult _temp = pRtn.bData as GetPersonTravelDoc_MasterResult;
                    var q = PersonTravelDocLstData.ToList().IndexOf(PersonTravelDocLstData.Where(obj => obj.RowID == _temp.RowID).FirstOrDefault());
                    if (q > -1) {
                        PersonTravelDocLstData.RemoveAt(q);
                        PersonTravelDocLstData.Insert(q, _temp);
                        IsDirty = true;
                    }
                }

            if (PersonTravelDocLstData != null && PersonTravelDocLstData.Count() > 0) {
                LoadBlackCheck();
            }
        }

        private void SetClienTravelDocInfoSetting() {
            ClientTravelDocData = new ObservableCollection<SetClientTravelDocInfoResult>();

            SetClientTravelDocInfoResult rt;
            if (PersonTravelDocLstData != null && PersonTravelDocLstData.Count > 0) {
                foreach (GetPersonTravelDoc_MasterResult item in PersonTravelDocLstData) {
                    rt = new SetClientTravelDocInfoResult();
                    rt.RowID = item.RowID;
                    rt.wPersonRID = item.wPersonRID;
                    rt.wRefRID = item.wRefRID == 0 ? -1 : item.wRefRID;
                    rt.wIDType = item.wIDType;
                    rt.wEnglishPinyin = string.IsNullOrEmpty(item.wEnglishPinyin) ? string.Empty : item.wEnglishPinyin;
                    rt.wIDNo = item.wIDNo;
                    rt.wIssueAt = item.wIssueAt;
                    rt.wExpiryDate = item.wExpiryDate;
                    rt.wRemark = item.wRemark;
                    rt.wStatus = item.wStatus;
                    rt.wUpdBy = (long)LoginInfo.wUserRid;
                    rt.wUpdDt = RollsMary.Share.Utils.Now;

                    if (PersonResultData != null && PersonResultData.RowID > 0) {
                        rt.wPersonRID = PersonResultData.RowID;
                    }

                    ClientTravelDocData.Add(rt);
                }
            }
        }

        private async void LoadPersonTravelDocData(Int64 personId, bool flag = false) {
            GetPersonTravelDocRt _rt = new GetPersonTravelDocRt() {
                pCName = personId.ToString(),
                pIDType = string.Empty,
                pIDNo = string.Empty,
                pStatus = ' ',
                pwLangCd = LoginInfo.wUsrSysLang,
                bPageSize = 999,
                bPageNum = 1,
                bIp = LoginInfo.wCurrentIp
            };

            GetPersonTravelDocRp _u = await __repository.GetPersonTravelDocAsync(_rt);
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                PersonTravelDocLstData = new ObservableCollection<GetPersonTravelDoc_MasterResult>(_u.wLst);
                if (flag) {
                    SetAndSaveDocumentDataInformation();//點擊save時 才執行
                    ImageList.Clear();
                }
            }

            //因爲如果PersonTravelDocLstData有Record， 本身已經Handler了LoadBlackCheck
            if (PersonTravelDocLstData == null || PersonTravelDocLstData.Count() == 0) {
                // 2020-07-22 16:30 OP#39426 黑名單增加提示條件  訂務內加入客戶資料時 所選的客人 hit中需要有黑名單提示
                LoadBlackCheck();
            }

        }

        private void LoadBlackCheck() {
            // 2020-07-22 16:30 OP#39426 黑名單增加提示條件  訂務內加入客戶資料時 所選的客人 hit中需要有黑名單提示 CUST_TRAVEL &  
            List<BlackListCheckModel> _blackListCheck = new List<BlackListCheckModel>() {
                            new BlackListCheckModel { LogType = "CUST_TRAVEL", CustFromDB = "CRM", AgentCodeIn = PersonResultData.wAgentCodeIn, CustName = PersonResultData.wCName ,
                             CustBirthDate =PersonResultData.wBirthdate  } };
            if (PersonTravelDocLstData != null) {
                foreach (var _doc in PersonTravelDocLstData) {
                    _blackListCheck.Add(new BlackListCheckModel() { LogType = "CUST_TRAVEL_ID", CustFromDB = "CRM", AgentCodeIn = PersonResultData.wAgentCodeIn, CustIDNo = _doc.wIDNo });
                }

            }
            LoadBlackListInfoByMatchKey(LoginInfo.wCompNo, _blackListCheck.ToArray());

        }

        private async void LoadBlackListInfoByMatchKey(int pCompNo, BlackListCheckModel[] pChecklist) {
            try {
                var _rp = await __baseRepository.GetBlackListInfoByMatchKeyV2Async(new GetBlackListInfoByMatchKeyV2Rt { pCompNo = pCompNo, pCheckLst = pChecklist });
                //var _rp = await __repository.GetBlackListInfoByMatchKeyV2Async(new GetBlackListInfoByMatchKeyV2Rt { pCompNo = pCompNo, pCheckLst = new BlackListCheckModel[] { new BlackListCheckModel { LogType = "AGENT_SUMMARY", AgentCodeIn = pAgentCodeIn, CustFromDB = "", CustomerRID = null, CustIDNo = "", CustName = "", CustBirthDate = null } } });
                if (_rp.msg == "OK") {
                    List<RollsMary.Base.ViewModel.Popup.BlackListItem> _BlackListItem = new List<RollsMary.Base.ViewModel.Popup.BlackListItem>();
                    if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                        string _blackCName = Lang.txtAgentBlackCName;
                        foreach (var item in _rp.wLst) {
                            string _blackBirthDate = "";
                            if (item.BirthDate != null) {
                                _blackBirthDate = ((DateTime)item.BirthDate).ToString(RollsMary.Share.Global.Constants.ConstantString.STR_DATE);
                            }
                            //string _blackListLogCondition = "";
                            //_blackListLogCondition = string.IsNullOrWhiteSpace(item.LogCondition) ? "" : RollsMary.Share.Global.OptionLst.LogConditionOptLst.Options.Where(w => w.Key == item.LogCondition).FirstOrDefault()?.Title;
                            string _blackListType = "";
                            _blackListType = string.IsNullOrWhiteSpace(item.BlackListType) ? "" : RollsMary.Share.Global.OptionLst.LogBlackListTypeOptLst.Options.Where(w => w.Key == item.BlackListType).FirstOrDefault()?.Title;
                            byte[] pbyte = null;
                            if (item.PhotoData != null) {
                                pbyte = item.PhotoData.ToArray();
                            }
                            _BlackListItem.Add(new RollsMary.Base.ViewModel.Popup.BlackListItem() {
                                BlackListName = item.BlackListName,
                                BlackListType = _blackListType,
                                BlackListCompName = item.BlackListCompName,
                                IDNo = item.IDNo,
                                IDTypeName = item.IDTypeName,
                                BirthDate = item.BirthDate,
                                IsMatchBirthDate = item.IsMatchBirthDate,
                                IsMatchIDNo = item.IsMatchIDNo,
                                IsMatchName = item.IsMatchName,
                                Remark = item.Remark + (!string.IsNullOrWhiteSpace(item.CheckName) ? string.Format(" " + Lang.txtCusHitBalckLst, item.CheckName, _blackListType) : ""),
                                //Photo = _image,
                                PhotoByte = pbyte,
                                PhotoGuid = item.PhotoUUID
                            }); ;
                        }

                        Messenger.Default.Send(new RollsMary.Base.Model.BlackLstMessage {
                            Title = Lang.txtBalckLst,
                            BlackList = _BlackListItem
                        });
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception _ex) {

                throw;
            } finally {
                __isFirstLoadedPersonResultData = false;
            }
        }
        #endregion

        #region PersonMemberCardInfo
        private void AddMemeberCard(ModelBase pRtn) {
            if (CasinoCardLstData == null)
                CasinoCardLstData = new ObservableCollection<GetPersonMemberCardResult>();

            if (CasinoCardLstData != null)
                if (pRtn.bActionType == ActionType.INSERT) {
                    CasinoCardLstData.Add(pRtn.bData as GetPersonMemberCardResult);
                    IsDirty = true;
                } else if (pRtn.bActionType == ActionType.UPDATE) {
                    GetPersonMemberCardResult _temp = pRtn.bData as GetPersonMemberCardResult;
                    var q = CasinoCardLstData.ToList().IndexOf(CasinoCardLstData.Where(obj => obj.RowID == _temp.RowID).FirstOrDefault());
                    if (q > -1) {
                        CasinoCardLstData.RemoveAt(q);
                        CasinoCardLstData.Insert(q, _temp);
                        IsDirty = true;
                    }
                }
        }

        private void SetPersonMemberCardInfoSetting() {

            CasinoCardData = new ObservableCollection<SetPersonMemberCardResult>();

            SetPersonMemberCardResult rt;
            if (CasinoCardLstData != null && CasinoCardLstData.Count > 0) {
                foreach (GetPersonMemberCardResult item in CasinoCardLstData) {
                    rt = new SetPersonMemberCardResult();
                    rt.RowID = item.RowID;
                    rt.wPersonRID = item.wPersonRID;
                    rt.wCardType = item.wCardType;
                    rt.wCardNo = item.wCardNo;
                    rt.wRemark = item.wRemark;
                    rt.wExpiryDate = item.wExpiryDate;
                    rt.wStatus = item.wStatus;
                    rt.wUpdBy = (long)LoginInfo.wUserRid;
                    rt.wUpdDt = RollsMary.Share.Utils.Now;

                    if (PersonResultData != null && PersonResultData.RowID > 0) {
                        rt.wPersonRID = PersonResultData.RowID;
                    }
                    CasinoCardData.Add(rt);
                }
            }
        }

        private void LoadPersonMemberCardInfoSetting(Int64 personId) {
            GetPersonMemberCardRt _rt = new GetPersonMemberCardRt() {
                pwStatus = Convert.ToChar(" "),
                pwPersonId = personId,
                bPageSize = 999,
                bPageNum = 1,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            GetPersonMemberCardRp _u = __repository.GetPersonMemberCard(_rt);
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                CasinoCardLstData = new ObservableCollection<GetPersonMemberCardResult>(_u.wLst);
            }
        }

        #endregion

        #region PersonPreferenceInfo

        private void AddPersonPreferences(ModelBase pRtn) {
            if (PersonPersonPreferenceLstData == null)
                PersonPersonPreferenceLstData = new ObservableCollection<GetPersonPreferenceResult>();

            if (PersonPersonPreferenceLstData != null)
                if (pRtn.bActionType == ActionType.INSERT) {
                    PersonPersonPreferenceLstData.Add(pRtn.bData as GetPersonPreferenceResult);
                    IsDirty = true;
                } else if (pRtn.bActionType == ActionType.UPDATE) {
                    GetPersonPreferenceResult _temp = pRtn.bData as GetPersonPreferenceResult;
                    var q = PersonPersonPreferenceLstData.ToList().IndexOf(PersonPersonPreferenceLstData.Where(obj => obj.RowID == _temp.RowID).FirstOrDefault());
                    if (q > -1) {
                        PersonPersonPreferenceLstData.RemoveAt(q);
                        PersonPersonPreferenceLstData.Insert(q, _temp);
                        IsDirty = true;
                    }
                }
        }

        private void SetPersonPreferenceInfoSetting() {

            PersonPreferenceResultData = new ObservableCollection<SetPersonPreferenceResult>();

            SetPersonPreferenceResult rt;
            if (PersonPersonPreferenceLstData != null && PersonPersonPreferenceLstData.Count > 0) {
                foreach (GetPersonPreferenceResult item in PersonPersonPreferenceLstData) {
                    rt = new SetPersonPreferenceResult();
                    rt.RowID = item.RowID;
                    rt.wPersonRid = item.wPersonRid;
                    rt.wPerferenceType = item.wPerferenceType;
                    rt.wPerferenceSubType = item.wPerferenceSubType;
                    rt.wRemark = item.wRemark;
                    rt.wSeqNo = item.wSeqNo;
                    rt.wUpdBy = (long)LoginInfo.wUserRid;
                    rt.wUpdDt = RollsMary.Share.Utils.Now;

                    if (PersonResultData != null && PersonResultData.RowID > 0) {
                        rt.wPersonRid = PersonResultData.RowID;
                    }
                    PersonPreferenceResultData.Add(rt);
                }
            }
        }

        private void LoadPersonPreferenceInfoSetting(Int64 personId) {
            GetPersonPreferenceRt _rt = new GetPersonPreferenceRt() {
                pwPersonId = personId,
                bPageSize = 999,
                bPageNum = 1,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            GetPersonPreferenceRp _u = __repository.GetPersonPreference(_rt);
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                PersonPersonPreferenceLstData = new ObservableCollection<GetPersonPreferenceResult>(_u.wLst);
            }
        }

        #endregion

        #region PersonRelationships
        private void AddPersonRelationships(ModelBase pRtn) {
            if (PersonRelationshipLstData == null)
                PersonRelationshipLstData = new ObservableCollection<GetPersonRelationshipResult>();

            if (PersonRelationshipLstData != null)
                if (pRtn.bActionType == ActionType.INSERT) {
                    PersonRelationshipLstData.Add(pRtn.bData as GetPersonRelationshipResult);
                    IsDirty = true;
                } else if (pRtn.bActionType == ActionType.UPDATE) {
                    GetPersonRelationshipResult _temp = pRtn.bData as GetPersonRelationshipResult;
                    var q = PersonRelationshipLstData.ToList().IndexOf(PersonRelationshipLstData.Where(obj => obj.RowID == _temp.RowID).FirstOrDefault());
                    if (q > -1) {
                        PersonRelationshipLstData.RemoveAt(q);
                        PersonRelationshipLstData.Insert(q, _temp);
                        IsDirty = true;
                    }
                }

        }

        private void SetPersonRelationshipInfoSetting() {

            PersonRelationshipData = new ObservableCollection<SetPersonRelationshipResult>();

            SetPersonRelationshipResult rt;
            if (PersonRelationshipLstData != null && PersonRelationshipLstData.Count > 0) {
                foreach (GetPersonRelationshipResult item in PersonRelationshipLstData) {
                    rt = new SetPersonRelationshipResult();
                    rt.RowID = item.RowID;
                    rt.wPersonRid = item.wPersonRid;
                    rt.wRelatePersonRid = item.wRelatePersonRid;
                    rt.wRelationType = item.wRelationType;
                    rt.wRemark = item.wRemark;
                    rt.wSeqNo = item.wSeqNo;
                    rt.wUpdBy = (long)LoginInfo.wUserRid;
                    rt.wUpdDt = RollsMary.Share.Utils.Now;
                    if (item.wRefRID > 0) {
                        rt.wRefRID = item.wRefRID ?? 0;
                    } else {
                        rt.wRefRID = -1;
                    }
                    rt.wStatus = item.wStatus;

                    //if (PersonResultData != null && PersonResultData.RowID > 0) {
                    //    rt.wPersonRid = PersonResultData.RowID;
                    //}
                    PersonRelationshipData.Add(rt);
                }
            }
        }

        private void LoadPersonRelationshipInfoSetting(Int64 personId) {
            GetPersonRelationshipRt _rt = new GetPersonRelationshipRt() {
                pwPersonId = personId,
                bPageSize = 999,
                bPageNum = 1,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            GetPersonRelationshipRp _u = __repository.GetPersonRelationship(_rt);
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                PersonRelationshipLstData = new ObservableCollection<GetPersonRelationshipResult>(_u.wLst);
            }
        }

        #endregion

        #region Travel Document Image Data binding and Functions

        private string __imgPath;
        public string ImgPath {
            get { return this.__imgPath; }
            set {
                Set(() => ImgPath, ref __imgPath, value);
            }
        }


        public GetDocumentByRowIDResult[] GetDocumentByRowID = null;

        #region  Save Image
        private void SetAndSaveDocumentDataInformation() {
            long? pRefId = null;
            if (PersonTravelDocLstData != null && PersonTravelDocLstData.Count > 0) {
                for (int i = 0; i < PersonTravelDocLstData.Count; i++) {
                    SaveImageData(ref pRefId, PersonTravelDocLstData[i]);
                }
            }
        }

        private void SaveImageData(ref long? pRefId, GetPersonTravelDoc_MasterResult getPersonTravelDocResult) {
            try {
                if (ImageList != null && ImageList.Count() > 0)
                    foreach (var tempImage in ImageList) {
                        //tempImage.wRefRID == getPersonTravelDocResult.RowID 說明客戶旅遊證件已經保存過，然後再來添加圖片的
                        //tempImage.RowID == getPersonTravelDocResult.wRefRID 說明在新增客戶旅遊證件時同時添加了圖片，
                        //getPersonTravelDocResult.wRefRID是在新增客戶旅遊證件的的時候獲取當前時間是唯一的
                        if ((tempImage.wRefRID == getPersonTravelDocResult.RowID || tempImage.wTmpRID == getPersonTravelDocResult.wRefRID) && tempImage.RowID == 0) {//只保存新增的图片
                            List<MasterService.GetDocumentResult> list = new List<MasterService.GetDocumentResult>();
                            list.Add(
                                     new MasterService.GetDocumentResult {
                                         RowID = 0,
                                         wCageCodeIn = LoginInfo.wCageCodeIn,
                                         wCompNo = LoginInfo.wCompMainNo,
                                         wFileData = tempImage.wFileData,
                                         wDesc = "Image File",
                                         wType = getPersonTravelDocResult.wDocumentName,
                                         wDocExt = tempImage.wDocExt,
                                         wRefTable = "mPersonTravelDoc",
                                         wRefRID = getPersonTravelDocResult.RowID,
                                         wDocName = tempImage.wDocName,
                                         wCategory = "Customer",
                                         wStatus = 'A',
                                         wSysRemark = "Test",
                                         wUpdBy = (long)LoginInfo.wUserRid,
                                         wUpdDt = RollsMary.Share.Utils.Now,
                                     });
                            MasterService.SetDocumentRt rt = new MasterService.SetDocumentRt();
                            rt.pByteFile = tempImage.wFileData.ToArray();
                            rt.pDocumentModel = list.ToArray();
                            rt.bUsrId = LoginInfo.wUserId;
                            rt.bMainCompNo = LoginInfo.wCompMainNo;
                            rt.bActionType = 'I';
                            rt.bIp = LoginInfo.wCurrentIp;

                            MasterService.SetDocumentRp rp = __repository.SetDocument(rt);
                        }
                    }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "SaveImageData", ParamIn.bActionType.ToString(), ex.Message));
            }
        }

        //public void LoadImage(long RefID) {
        //    GetDocumentByRowIDRt _rt = new GetDocumentByRowIDRt() {
        //        pRowID = RefID,
        //        pAgentCodeIn = PersonResultData.wAgentCodeIn
        //    };
        //    GetDocumentByRowIDRp _u = __shareRepository.GetDocumentByRowID(_rt);
        //    if (_u.msg == "OK") {
        //        if (_u.wRecordCount > 0) {
        //            try {
        //                GetDocumentByRowIDResult[] _lst = _u.wLst;
        //                GetDocumentByRowID = _u.wLst;
        //                _lst.Select(x => x.wFileData).FirstOrDefault();

        //            } catch (Exception ex) {
        //                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "LoadImage ", ParamIn.bActionType.ToString(), ex.Message));
        //            }
        //        }
        //    }
        //}

        #endregion

        #endregion



        //if rowid is -1 which means that the client comes from mAgent data table, try to add a new data into mPerson data table
        private Task<long> AddPersonAsync(GetPersonAuth_MasterResult personInfo) {
            return Task.Factory.StartNew<long>(() => {
                if (personInfo != null && personInfo.RowID <= 0) {
                    List<SetPersonResult> list = new List<SetPersonResult> {
                    new SetPersonResult {
                        wRefRID = personInfo.wRefRID,
                        wAgentCodeIn = personInfo.wAgentCodeIn,
                        wCName = personInfo.wCName ?? "",
                        wEName = personInfo.wEName ?? "",
                        wNickname = personInfo.wNickname ?? "",
                        wRole = personInfo.wRole ?? "",
                        wSpeakLangCd = personInfo.wSpeakLangCd ?? "",
                        wWritenLangCd = personInfo.wWritenLangCd ?? "",
                        wGender = personInfo.wGender ?? ' ',
                        wBirthdate = personInfo.wBirthdate,
                        wNationality = SelectedNationality?.Key ?? "",
                        wProvince = personInfo.wProvince ?? "",
                        wAddress = personInfo.wAddress ?? "",
                        wTelBusiness = "",
                        wTelHome = "",
                        wTelOther = "",
                        wStatus = personInfo.wStatus,
                        wUpdBy = (long)LoginInfo.wUserRid,
                        wUpdDt = RollsMary.Share.Utils.Now,
                    }
                };

                    SetPersonRt rt = new SetPersonRt();
                    rt.pLst = list.ToArray();
                    rt.bActionType = 'I';
                    rt.bMainCompNo = LoginInfo.wCompMainNo;
                    rt.bIp = LoginInfo.wCurrentIp;

                    var result = this.__repository.SetPerson(rt, ActionType.INSERT);
                    if (result.msg == "OK" && result.wLst.Any()) {
                        return result.wLst[0].RowID;
                    } else { return -1; }
                } else {
                    return personInfo?.RowID ?? -1;
                }
            });
        }
    }
}
