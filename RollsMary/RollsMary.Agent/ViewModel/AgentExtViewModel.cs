using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace RollsMary.Agent.ViewModel {
    public class AgentExtViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            if (UcTelVM != null) {
                UcTelVM.Cleanup();
            }

            if (UcPhotoVM != null) {
                UcPhotoVM.Cleanup();
            }

            if (UcNationVM != null) {
                UcNationVM.Cleanup();
            }

            if (UcMDBossNationVM != null) {
                UcMDBossNationVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentExtViewModel>(TypeKey);
        }

        #region properties
        private IAgentRepository __repository;
        private char _actionType = 'U';
        private string _oldNickName = "";
        private string _oldAgentType = "";

        public AgentExtViewModel(IAgentRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region ICommand

        #endregion

        #region Getter and Setter
        private List<Share.Models.Option> __AgentMarketLevelLst = new List<Share.Models.Option>();
        public List<Share.Models.Option> AgentMarketLevelLst { get { return __AgentMarketLevelLst; } set { Set(() => AgentMarketLevelLst, ref __AgentMarketLevelLst, value); } }

        private List<Share.Models.Option> __AccountTypeLst = new List<Share.Models.Option>();
        public List<Share.Models.Option> AccountTypeLst { get { return __AccountTypeLst; } set { Set(() => AccountTypeLst, ref __AccountTypeLst, value); } }

        private ObservableCollection<mLookupModel> _agentTypeList;

        public ObservableCollection<mLookupModel> AgentTypeList {
            get { return _agentTypeList; }
            set {
                Set(() => AgentTypeList, ref _agentTypeList, value);
            }
        }

        private GetAgentExtByAgentCodeInResult _AgentExtByAgentCodeIn;
        public GetAgentExtByAgentCodeInResult AgentExtByAgentCodeIn { get { return _AgentExtByAgentCodeIn; } set { Set(() => AgentExtByAgentCodeIn, ref _AgentExtByAgentCodeIn, value); } }

        private GetAgentExtByAgentCodeInResult _tmpAgentExtByAgentCodeIn;
        public GetAgentExtByAgentCodeInResult tmpAgentExtByAgentCodeIn { get { return _tmpAgentExtByAgentCodeIn; } set { Set(() => tmpAgentExtByAgentCodeIn, ref _tmpAgentExtByAgentCodeIn, value); } }

        private string __prevMarketLevelType;
        public string prevMarketLevelType { get { return __prevMarketLevelType; } set { Set(() => prevMarketLevelType, ref __prevMarketLevelType, value); } }

        private char __prevIsPatron;
        public char prevIsPatron { get { return __prevIsPatron; } set { Set(() => prevIsPatron, ref __prevIsPatron, value); } }

        private GetAgentSummaryResult __AgentSummaryData = new GetAgentSummaryResult();
        public GetAgentSummaryResult AgentSummaryData {
            get {
                if (__AgentSummaryData == null)
                    __AgentSummaryData = new GetAgentSummaryResult();

                return __AgentSummaryData;
            }
            private set {
                Set(() => AgentSummaryData, ref __AgentSummaryData, value);
            }
        }

        private GetAgent_ByKeyResult _agentDtlResult;

        public GetAgent_ByKeyResult AgentDtlResult {
            get {
                return _agentDtlResult;
            }
            set {
                Set(() => AgentDtlResult, ref _agentDtlResult, value);
            }
        }


        private DataList<GetUsrSMSTel_ByUserResult> __UsrSMSTel_ByUser;

        public DataList<GetUsrSMSTel_ByUserResult> UsrSMSTel_ByUser {
            get { return __UsrSMSTel_ByUser; }
            set {
                Set(() => UsrSMSTel_ByUser, ref __UsrSMSTel_ByUser, value);
            }
        }

        private DataList<GetUsrSMSGroupSetResult> __UsrSMSGroupSet;

        public DataList<GetUsrSMSGroupSetResult> UsrSMSGroupSet {
            get { return __UsrSMSGroupSet; }
            set {
                Set(() => UsrSMSGroupSet, ref __UsrSMSGroupSet, value);
            }
        }

        private UcTelViewModel __UcTelVM;

        public UcTelViewModel UcTelVM {
            get {
                if (__UcTelVM == null) {
                    __UcTelVM = new UcTelViewModel();
                }
                return __UcTelVM;
            }
        }

        private string _wIsMDCount;
        public string wIsMDCount {
            get { return _wIsMDCount; }
            set {
                Set(() => _wIsMDCount, ref _wIsMDCount, value);
            }
        }

        private decimal _wMDAdjust;

        public decimal wMDAdjust {
            get { return _wMDAdjust; }
            set {
                Set(() => _wMDAdjust, ref _wMDAdjust, value);
            }
        }

        private string _wAgentTypeRemark;

        public string wAgentTypeRemark {
            get { return _wAgentTypeRemark; }
            set {
                Set(() => _wAgentTypeRemark, ref _wAgentTypeRemark, value);
            }
        }

        private string __prevNationality;
        public string prevNationality { get { return __prevNationality; } set { Set(() => prevNationality, ref __prevNationality, value); } }

        private string __prevProvinceCode;
        public string prevProvinceCode { get { return __prevProvinceCode; } set { Set(() => prevProvinceCode, ref __prevProvinceCode, value); } }

        private string __prevProvinceDesc;
        public string prevProvinceDesc { get { return __prevProvinceDesc; } set { Set(() => prevProvinceDesc, ref __prevProvinceDesc, value); } }

        private string __prevCityCode;
        public string prevCityCode { get { return __prevCityCode; } set { Set(() => prevCityCode, ref __prevCityCode, value); } }

        private string __prevCityDesc;
        public string prevCityDesc { get { return __prevCityDesc; } set { Set(() => prevCityDesc, ref __prevCityDesc, value); } }

        private string __prevCountyDesc;
        public string prevCountyDesc { get { return __prevCountyDesc; } set { Set(() => prevCountyDesc, ref __prevCountyDesc, value); } }

        private string __prevPhotoGUID;
        public string prevPhotoGUID { get { return __prevPhotoGUID; } set { Set(() => prevPhotoGUID, ref __prevPhotoGUID, value); } }

        private string __prevEmail;
        public string prevEmail { get { return __prevEmail; } set { Set(() => prevEmail, ref __prevEmail, value); } }

        private string __prevQQ;
        public string prevQQ { get { return __prevQQ; } set { Set(() => prevQQ, ref __prevQQ, value); } }

        private string __prevWeChat;
        public string prevWeChat { get { return __prevWeChat; } set { Set(() => prevWeChat, ref __prevWeChat, value); } }

        private string __prevWhatsApp;
        public string prevWhatsApp { get { return __prevWhatsApp; } set { Set(() => prevWhatsApp, ref __prevWhatsApp, value); } }

        private string __prevLINE;
        public string prevLINE { get { return __prevLINE; } set { Set(() => prevLINE, ref __prevLINE, value); } }

        private UcPhotoViewModel _ucPhotoVM;
        private bool _NewPhoto = false;

        private string __prevMDBossProvinceCode;
        public string prevMDBossProvinceCode { get { return __prevMDBossProvinceCode; } set { Set(() => prevMDBossProvinceCode, ref __prevMDBossProvinceCode, value); } }

        private string __prevMDBossNationality;
        public string prevMDBossNationality { get { return __prevMDBossNationality; } set { Set(() => prevMDBossNationality, ref __prevMDBossNationality, value); } }

        public UcPhotoViewModel UcPhotoVM {
            get {
                if (_ucPhotoVM == null) {
                    _ucPhotoVM = new UcPhotoViewModel(Lang.txtUploadPhoto, FileCategory.AGENT.ToString(), "mAgent", null, FileType.PHOTO.ToString(), false);
                    _ucPhotoVM.borderThickness = 0;
                    _ucPhotoVM.IsAutoSave = false;
                }
                return _ucPhotoVM;
            }
        }

        private bool _IsEnableBossPhoto = true;
        public bool IsEnableBossPhoto {
            get { return _IsEnableBossPhoto; }
            set { Set(() => IsEnableBossPhoto, ref _IsEnableBossPhoto, value); }
        }

        public bool IsEnableAccountType {
            get { return LoginInfo.RoleFunctionList.Any(r => r.wActionType == "ACCTYPE" && r.wFunctionCd == "AGENTEXT"); }
        }


        public bool IsVisContactDetail {
            get { return Check_RoleFunction("CONTACT", ViewModelCode.AGENTEXT); }

        }

        public bool IsVisMDDetail {
            get { return Check_RoleFunction("MDDETAIL", ViewModelCode.AGENTEXT); }

        }

        public bool IsVisBasicInfo {
            get { return Check_RoleFunction("BASICINFO", ViewModelCode.AGENTEXT); }

        }
        public bool IsVisUpdateAccountTypeBtn {
            //2019-08-22 17:23:02 UE不Show 計算會籍的Buttton
            get { return !SysInfo.IsTelB; }

        }
        private List<GetUsrSMSGroupSetResult> __SMSData = new List<GetUsrSMSGroupSetResult>();
        private List<GetUsrSMSGroupSetResult> __AppData = new List<GetUsrSMSGroupSetResult>();

        private UcNationViewModel __UcNationVM;

        public UcNationViewModel UcNationVM {
            get {
                if (__UcNationVM == null) {
                    __UcNationVM = new UcNationViewModel();
                    __UcNationVM.PropertyChanged -= UcNationVMCountry_PropertyChanged;
                    __UcNationVM.PropertyChanged += UcNationVMCountry_PropertyChanged;
                }
                return __UcNationVM;
            }
        }

        private UcNationViewModel __UcMDBossNationVM;

        public UcNationViewModel UcMDBossNationVM {
            get {
                if (__UcMDBossNationVM == null) {
                    __UcMDBossNationVM = new UcNationViewModel();
                    __UcMDBossNationVM.PropertyChanged -= UcMDBossNationVMCountry_PropertyChanged;
                    __UcMDBossNationVM.PropertyChanged += UcMDBossNationVMCountry_PropertyChanged;
                }
                return __UcMDBossNationVM;
            }
        }

        private List<CountryCodeModel> _countryList;

        public List<CountryCodeModel> CountryList {
            get { return _countryList; }
            set {
                Set(() => CountryList, ref _countryList, value);
            }
        }

        public RelayCommand _agentType_Agent_SelectionChangedCommand = null;

        public RelayCommand AgentType_Agent_SelectionChangedCommand {
            get {
                if (_agentType_Agent_SelectionChangedCommand == null) {
                    _agentType_Agent_SelectionChangedCommand = new RelayCommand(
                       () => this.OnAgentType_Agent_SelectionChangedCommand());
                }
                return _agentType_Agent_SelectionChangedCommand;
            }
        }

        public RelayCommand _updateAccountTypeCommand = null;

        public RelayCommand UpdateAccountTypeCommand {
            get {
                if (_updateAccountTypeCommand == null) {
                    _updateAccountTypeCommand = new RelayCommand(() => this.UpdateAgentAccountType());
                }
                return _updateAccountTypeCommand;
            }
        }

        public bool __isSensitiveAltered = false;

        private string __prevAgentType;
        public string prevAgentType { get { return __prevAgentType; } set { Set(() => prevAgentType, ref __prevAgentType, value); } }

        private string __prevNickName;
        public string prevNickName { get { return __prevNickName; } set { Set(() => prevNickName, ref __prevNickName, value); } }

        private string __prevMDBossCName;
        public string prevMDBossCName { get { return __prevMDBossCName; } set { Set(() => prevMDBossCName, ref __prevMDBossCName, value); } }

        private DateTime? __prevMDBossBirthDate;
        public DateTime? prevMDBossBirthDate { get { return __prevMDBossBirthDate; } set { Set(() => prevMDBossBirthDate, ref __prevMDBossBirthDate, value); } }
        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTEXT;
            SetDtlTitleName(Lang.txtAgentDtl);
            ModuleTitle = Lang.txtAgentDtl;

            base.Set_ViewModel();
        }

        public override void Preload() {
            AgentTypeList = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "AGENTTYPE" && x.wLang == SysInfo.LANGUAGE).OrderBy(q => q.wSeqNo));
            //AgentTypeList.Insert(0, new mLookupModel() { wType = "AGENTTYPE", wSeqNo = -1, wCode = "", wTitle = "" });
            if (ParamIn.bData is GetAgentSummaryResult) {

                //Data Binding
                AgentMarketLevelLst = Func.Get_ValueSource("MarketLevelType", false).ToList();
                AgentSummaryData = (GetAgentSummaryResult)ParamIn.bData;
                _oldNickName = AgentSummaryData.wNickName;
                _oldAgentType = AgentSummaryData.wAgentType;

                OnAgentType_Agent_SelectionChangedCommand();
                //Load mAgentExt
                GetAgentExtByAgentCodeInRt _rt = new GetAgentExtByAgentCodeInRt() {
                    pAgentCodeIn = AgentSummaryData.wAgentCodeIn
                };
                GetAgentExtByAgentCodeInRp _u = __repository.GetAgentExtByAgentCodeIn(_rt);
                if (_u.msg == "OK") {
                    if (_u.wLst.Any()) {
                        AgentExtByAgentCodeIn = _u.wLst.FirstOrDefault();
                        prevMarketLevelType = AgentExtByAgentCodeIn.wMarketLevelType;
                        prevIsPatron = AgentExtByAgentCodeIn.wIsPatron;
                        _actionType = 'U';
                        if (!string.IsNullOrEmpty(AgentExtByAgentCodeIn.wMDBossAgentCodeIn)) {
                            UcPhotoVM.wRefRID = Convert.ToInt64(AgentExtByAgentCodeIn.wMDBossAgentCodeIn);
                            IsEnableBossPhoto = true;
                        } else
                            IsEnableBossPhoto = false;

                    } else {
                        AgentExtByAgentCodeIn = new GetAgentExtByAgentCodeInResult {
                            wAgentCodeIn = _rt.pAgentCodeIn,
                            wStopM = 'N',
                            wStopSettleTran = 'N',
                            wCreditBlackList = 'N',
                            wStopExp = 'N',
                            wExpAutoPay = 'N',
                            wMarketLevelType = "EMPTY",
                            wSmallAmount = 'N',
                            wRollSMSUnderAgent = 'N',
                            wInternalUse = 'N',
                            wIsSupremacy = 'N',
                            wIsPatron = 'N',
                            wIsManualAgentType = 'N',
                            wMDAdjust = 100,
                            wAgentTypeRemark = "EMPTY",



                        };

                        UcNationVM.LoadNationData(string.Empty, string.Empty, string.Empty, string.Empty);
                        UcMDBossNationVM.LoadNationData(string.Empty, string.Empty, string.Empty, string.Empty);

                        _actionType = 'I';
                        prevMarketLevelType = "EMPTY";
                        prevIsPatron = 'N';
                    }


                    prevProvinceCode = AgentExtByAgentCodeIn.wProvinceCode ?? "";
                    prevProvinceDesc = AgentExtByAgentCodeIn.wProvinceDesc ?? "";
                    prevCityCode = AgentExtByAgentCodeIn.wCityCode ?? "";
                    prevCityDesc = AgentExtByAgentCodeIn.wCityDesc ?? "";
                    prevCountyDesc = AgentExtByAgentCodeIn.wCountyDesc ?? "";

                    prevMDBossNationality = AgentExtByAgentCodeIn.wMDBossNationality ?? "";
                    prevMDBossProvinceCode = AgentExtByAgentCodeIn.wMDBossProvinceCode ?? "";

                    prevMDBossCName = AgentExtByAgentCodeIn.wMDBossCName ?? "";
                    prevMDBossBirthDate = AgentExtByAgentCodeIn.wMDBossBirthDate;

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
                LoadMAgent();
                LoadUsrSMSGroupSet(AgentSummaryData.wAgentCodeIn);
                LoadUsrSMSTel_ByUser(AgentSummaryData.wAgentCodeIn);
                LoadCountryLst();
            }

            base.Preload();
        }

        public async void LoadMAgent() {
            GetAgent_ByKeyRp _rp = await __repository.GetAgent_ByKey(AgentSummaryData.RowID);

            if (_rp != null) {
                if (_rp.msg == "OK" && _rp.wResult != null) {
                    AgentDtlResult = _rp.wResult;

                    if (AgentExtByAgentCodeIn != null) {
                        UcNationVM.LoadNationData(AgentDtlResult.wNationality, AgentExtByAgentCodeIn.wProvinceCode, AgentExtByAgentCodeIn.wCityCode, AgentExtByAgentCodeIn.wCountyCode);
                        UcMDBossNationVM.LoadNationData(AgentExtByAgentCodeIn.wMDBossNationality ?? string.Empty, AgentExtByAgentCodeIn.wMDBossProvinceCode ?? string.Empty,
                            AgentExtByAgentCodeIn.wMDBossCityCode ?? string.Empty, AgentExtByAgentCodeIn.wMDBossCountyCode ?? string.Empty);
                    }

                    if (AgentDtlResult.wNationality == "CHN") { UcNationVM.VisDetail = Visibility.Visible; } else { UcNationVM.VisDetail = Visibility.Collapsed; }
                    prevNationality = AgentDtlResult.wNationality;
                    prevEmail = AgentDtlResult.wEmail;
                    prevQQ = AgentDtlResult.wQQ;
                    prevWeChat = AgentDtlResult.wWeChat;
                    prevWhatsApp = AgentDtlResult.wWhatsapp;
                    prevLINE = AgentDtlResult.wLine;

                    prevAgentType = AgentDtlResult.wAgentType;
                    prevNickName = AgentDtlResult.wNickName;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
                }
            }
        }

        private async void LoadUsrSMSGroupSet(string pAgentCodeIn) {
            GetUsrSMSGroupSetRp _rp = await __repository.GetUsrSMSGroupSetAsync(new GetUsrSMSRt() {
                pAgentCodeIn = pAgentCodeIn
            });
            if (_rp.msg == "OK") {
                if (_rp.wLst.Count() > 0) {
                    UsrSMSGroupSet = new DataList<GetUsrSMSGroupSetResult>(_rp.wLst);
                } else {
                    UsrSMSGroupSet = new DataList<GetUsrSMSGroupSetResult>();

                    foreach (var item in Share.Global.OptionLst.SMSGroupTypeLst.Options_Agent) {
                        UsrSMSGroupSet.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = item.Key, wOutputType = "SMS_UO", wStatus = 'A', wAgentCodeIn = pAgentCodeIn });
                        UsrSMSGroupSet.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = item.Key, wOutputType = "APP_UO", wStatus = 'A', wAgentCodeIn = pAgentCodeIn });
                    }
                }

                UcTelVM.SMSData = new List<object>(UsrSMSGroupSet.Where(q => q.wOutputType == "SMS_UO"));
                UcTelVM.AppData = new List<object>(UsrSMSGroupSet.Where(q => q.wOutputType == "APP_UO"));
                foreach (GetUsrSMSGroupSetResult result in UcTelVM.SMSData)
                    __SMSData.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = result.wSMSGrp, wOutputType = "SMS_UO", wStatus = result.wStatus, wAgentCodeIn = result.wAgentCodeIn });
                foreach (GetUsrSMSGroupSetResult result in UcTelVM.AppData)
                    __AppData.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = result.wSMSGrp, wOutputType = "APP_UO", wStatus = result.wStatus, wAgentCodeIn = result.wAgentCodeIn });

            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }
        }

        private async void LoadUsrSMSTel_ByUser(string pAgentCodeIn) {
            GetUsrSMSTel_ByUserRp _rp = await __repository.GetUsrSMSTel_ByUserAsync(new GetUsrSMSRt() {
                pAgentCodeIn = pAgentCodeIn
            });

            if (_rp.msg == "OK") {
                UsrSMSTel_ByUser = new DataList<GetUsrSMSTel_ByUserResult>(_rp.wLst.Where(w => w.wSMSGrp.StartsWith("SMS_")).ToList());
            }
        }

        public override bool Before_SaveCommand() {
            //如果有等待審批中的數據直接返回ERROR
            CheckAccountInfoApplicationByAgentCodeInRp _rp = new CheckAccountInfoApplicationByAgentCodeInRp();
            _rp = __repository.CheckAccountInfoApplicationByAgentCodeIn(new CheckAccountInfoApplicationByAgentCodeInRt() { pAgentCodeIn = AgentSummaryData.wAgentCodeIn, pAlteredAgentCodeIn = AgentSummaryData.wAgentCodeIn });
            if (_rp.wLst.Any()) {
                ShowMessage(DialogType.Error, Lang.global_MsgErrAccountApplicationInProgress);
                return false;
            }

            if (!Check_AgentNickname(AgentSummaryData.wNickName)) {
                ShowMessage(DialogType.Error, Lang.msgAgent_Nickname_Error);
                return false;
            }
            if (AgentDtlResult == null) {
                return false;
            }

            //OP#16387編輯資訊加權限可修改不活躍戶口幕佬資料  20180315
            // if (AgentDtlResult.wStatus == 'I' || AgentDtlResult.wStatus == 'T') {
            if ((AgentDtlResult.wStatus == 'I' && !CheckRoleFunctionByActionType("NOTSENDSMS")) || AgentDtlResult.wStatus == 'T') {
                ShowMessage(DialogType.Error, Lang.msgCannotSaveInactiveAndTerminate);
                return false;
            }

            //OP#12731 - 代理,玩家及股東級別
            //if (string.IsNullOrEmpty(AgentSummaryData.wAccountType)) {
            //    ShowMessage(DialogType.Error, Lang.statusPlsSelect + Lang.wAccountType);
            //    return false;
            //}

            if (!string.IsNullOrEmpty(prevNationality) && string.IsNullOrEmpty(UcNationVM.EnteredCountry.wCountryCode)) {
                ShowMessage(DialogType.Error, Lang.msgAgent_Nationality_Error);
                return false;
            }

            if (UcNationVM.EnteredCountry.wCountryCode == "CHN" && !string.IsNullOrEmpty(prevProvinceCode) && string.IsNullOrEmpty(UcNationVM.EnteredProvince.wCountryCode)) {
                ShowMessage(DialogType.Error, Lang.msgAgent_Province_Error);
                return false;
            }

            if (!string.IsNullOrEmpty(prevMDBossNationality) && string.IsNullOrEmpty(UcMDBossNationVM.EnteredCountry.wCountryCode)) {
                ShowMessage(DialogType.Error, Lang.msgAgent_Nationality_Error);
                return false;
            }

            if (UcMDBossNationVM.EnteredCountry.wCountryCode == "CHN" && !string.IsNullOrEmpty(prevMDBossProvinceCode) && string.IsNullOrEmpty(UcMDBossNationVM.EnteredProvince.wCountryCode)) {
                ShowMessage(DialogType.Error, Lang.msgAgent_Province_Error);
                return false;
            }

            if (UcMDBossNationVM.EnteredCountry.wCountryCode == "CHN" && !string.IsNullOrEmpty(prevMDBossProvinceCode) && string.IsNullOrEmpty(UcMDBossNationVM.EnteredProvince.wCountryCode)) {
                ShowMessage(DialogType.Error, Lang.msgAgent_Province_Error);
                return false;
            }

            if (UcNationVM.EnteredCountry.wCountryCode == "CHN" && string.IsNullOrEmpty(UcNationVM.EnteredProvince.wCountryCode)) {
                ShowMessage(DialogType.Error, Lang.msgAgent_Province_Error);
                return false;
            }

            if ((((string.IsNullOrEmpty(prevMDBossCName) ? "" : prevMDBossCName) != (string.IsNullOrEmpty(AgentExtByAgentCodeIn.wMDBossCName) ? "" : AgentExtByAgentCodeIn.wMDBossCName) ||
                prevMDBossBirthDate != AgentExtByAgentCodeIn.wMDBossBirthDate) && AgentExtByAgentCodeIn.wIsPatron == 'Y') || AgentExtByAgentCodeIn.wIsPatron != prevIsPatron) {
                if (prevAgentType != AgentSummaryData.wAgentType || prevNickName != AgentSummaryData.wNickName) {
                    ShowMessage(DialogType.Error, Lang.global_MsgErrSaveSensitiveData);
                    return false;
                }
                __isSensitiveAltered = true;
            } else {
                __isSensitiveAltered = false;
            }
			
            return base.Before_SaveCommand();
        }


        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        #endregion

        #region private functions
        private async void SaveData() {
            prevPhotoGUID = UcPhotoVM.wPhotoGuid ?? "";
            if (UcPhotoVM.NewPhoto && !string.IsNullOrEmpty(AgentExtByAgentCodeIn.wMDBossAgentCodeIn)) {
                //UcPhotoVM.wRefRID = Convert.ToInt64(AgentExtByAgentCodeIn.wMDBossAgentCodeIn);
                _NewPhoto = true;
                UcPhotoVM.SaveFile(UcPhotoVM.wRefRID.ToString(), base.UpdateUserRid);
            }

            if (UcNationVM.EnteredProvince != null) {
                AgentExtByAgentCodeIn.wProvinceCode = UcNationVM.EnteredProvince.wCountryCode ?? "";

            }
            if (UcNationVM.EnteredCounty != null) {
                AgentExtByAgentCodeIn.wCountyCode = UcNationVM.EnteredCounty.wCountryCode ?? "";

            }
            if (UcNationVM.EnteredCity != null) {
                AgentExtByAgentCodeIn.wCityCode = UcNationVM.EnteredCity.wCountryCode ?? "";
            }

            if (UcNationVM.EnteredCountry != null) {
                AgentDtlResult.wNationality = UcNationVM.EnteredCountry.wCountryCode ?? "";
                AgentDtlResult.wNationalityDesc = UcNationVM.EnteredCountry.wCName ?? "";
                AgentExtByAgentCodeIn.wNationality = UcNationVM.EnteredCountry.wCountryCode ?? "";
            }

            if (UcMDBossNationVM.EnteredProvince != null) {
                AgentExtByAgentCodeIn.wMDBossProvinceCode = UcMDBossNationVM.EnteredProvince.wCountryCode ?? "";

            }
            if (UcMDBossNationVM.EnteredCounty != null) {
                AgentExtByAgentCodeIn.wMDBossCountyCode = UcMDBossNationVM.EnteredCounty.wCountryCode ?? "";

            }
            if (UcMDBossNationVM.EnteredCity != null) {
                AgentExtByAgentCodeIn.wMDBossCityCode = UcMDBossNationVM.EnteredCity.wCountryCode ?? "";
            }

            if (UcMDBossNationVM.EnteredCountry != null) {
                AgentExtByAgentCodeIn.wMDBossNationality = UcMDBossNationVM.EnteredCountry.wCountryCode ?? "";
            }

            List<GetAgentExtByAgentCodeInResult> _tempResult = new List<GetAgentExtByAgentCodeInResult>();
            List<GetUsrSMSTel_ByUserResult> _usrSMSTelChangeList = UsrSMSTel_ByUser.GetChange().ToList();
            List<GetUsrSMSGroupSetResult> _usrSMSGroupChangeList = UsrSMSGroupSet.GetChange().ToList();
            _tempResult.Add(AgentExtByAgentCodeIn);

            try {
                if (_tempResult.Count > 0) {
                    foreach (var item in _tempResult) {
                        item.wUpdBy = base.UpdateUserRid ?? 0;
                        item.wUpdDt = DateTime.UtcNow.AddHours(8);

                        foreach (var _col in item.GetType().GetProperties()) {
                            // Check char column and value is null, set default value for Transform XML
                            if (_col.PropertyType.Equals(typeof(char)) &&
                                _col.GetValue(item).Equals(char.MinValue)) {
                                _col.SetValue(item, 'N');
                            }
                        }
                    }
                }
                SetAgentExtRt _rt = new SetAgentExtRt() { pData = _tempResult.ToArray(), bActionType = _actionType, bMainCompNo = LoginInfo.wCompMainNo, bMainCageCodeIn = LoginInfo.wCageMainCodeIn };

                if (__isSensitiveAltered) {
                    string _sensitiveContentChangeStr = "";
                    _sensitiveContentChangeStr += Environment.NewLine;
                    _sensitiveContentChangeStr += "幕佬-MD提供" + Environment.NewLine;
                    if (prevMDBossCName != AgentExtByAgentCodeIn.wMDBossCName) {
                        _sensitiveContentChangeStr += "中文名稱 " + Environment.NewLine + "由" + prevMDBossCName + " 改為 " + AgentExtByAgentCodeIn.wMDBossCName + Environment.NewLine;
                    }
                    if (prevMDBossBirthDate != AgentExtByAgentCodeIn.wMDBossBirthDate) {
                        _sensitiveContentChangeStr += "出生日期 " + Environment.NewLine + "由" + (prevMDBossBirthDate == null ? "" : (prevMDBossBirthDate ?? DateTime.Today).ToString(ConstantString.STR_DATE)) + " 改為 " + (AgentExtByAgentCodeIn.wMDBossBirthDate == null ? "" : (AgentExtByAgentCodeIn.wMDBossBirthDate ?? DateTime.Today).ToString(ConstantString.STR_DATE)) + Environment.NewLine;
                    }

                    var _rtn = await __repository.SetProcessAccountInfoApplication_AgentExt(_rt, AgentDtlResult.wAgentCodeIn, _sensitiveContentChangeStr, base.UpdateUserRid ?? 0, base.UpdateUserRid ?? 0);

                    if (_rtn.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        Run_CloseCommand(PopupResultType.Success);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rtn.msg);
                    }
                } else {

                    string _msg = await __repository.SetAgentExt(_rt);

                    string _fromValue = string.Empty;
                    string _toValue = string.Empty;
                    string _contentChangeStr = "";
                    _contentChangeStr += Environment.NewLine;
                    bool isSendSMS = false;

                    IsBusy = true;

                    Share.Models.SMS.SMSAgentUpdateChangeModel _org = new Share.Models.SMS.SMSAgentUpdateChangeModel {
                        wAgentType = AgentDtlResult.wAgentType,
                        wMarketLevelType = prevMarketLevelType,
                        wIsPatron = prevIsPatron,
                        wNationality = _countryList.Where(q => q.wCountryCode == prevNationality).Any() ? _countryList.Where(q => q.wCountryCode == prevNationality).FirstOrDefault().wCName : "",
                        wProvince = prevProvinceDesc,
                        wCity = prevCityDesc,
                        wCounty = prevCountyDesc,
                        wNickName = _oldNickName ?? "",
                        wMDBossPhoto = prevPhotoGUID,
                        wEmail = prevEmail,
                        wQQ = prevQQ,
                        wWeChat = prevWeChat,
                        wWhatsApp = prevWhatsApp,
                        wLINE = prevLINE
                    };


                    Share.Models.SMS.SMSAgentUpdateChangeModel _new = new Share.Models.SMS.SMSAgentUpdateChangeModel {
                        wAgentType = AgentSummaryData.wAgentType,
                        wMarketLevelType = AgentExtByAgentCodeIn.wMarketLevelType,
                        wIsPatron = AgentExtByAgentCodeIn.wIsPatron,
                        wNationality = _countryList.Where(q => q.wCountryCode == AgentDtlResult.wNationality).Any() ? _countryList.Where(q => q.wCountryCode == AgentDtlResult.wNationality).FirstOrDefault().wCName : "",
                        wProvince = UcNationVM.EnteredProvince.wCName ?? "",
                        wCity = UcNationVM.EnteredCity.wCName ?? "",
                        wCounty = UcNationVM.EnteredCounty.wCName ?? "",
                        wNickName = AgentSummaryData.wNickName ?? "",
                        wMDBossPhoto = _NewPhoto ? DateTime.UtcNow.Ticks.ToString() : prevPhotoGUID, //UcPhotoVM.wPhotoGuid,
                        wEmail = AgentDtlResult.wEmail,
                        wQQ = AgentDtlResult.wQQ,
                        wWeChat = AgentDtlResult.wWeChat,
                        wWhatsApp = AgentDtlResult.wWhatsapp,
                        wLINE = AgentDtlResult.wLine
                    };

                    _contentChangeStr += GetSMSAgentUpdateContentStr(_org, _new, ref isSendSMS);


                    if (_msg == "OK") {
                        //OP#12731 - 代理,玩家及股東級別
                        //GetAgentAccountTypeTranV2LstResult _AgentAccountTypeLog = new GetAgentAccountTypeTranV2LstResult() {
                        //    RowID = 0,
                        //    wDate = DateTime.UtcNow.AddHours(8),
                        //    wAgentCodeIn = AgentDtlResult.wAgentCodeIn,
                        //    wAccountTypeFm = AgentDtlResult.wAccountType,
                        //    wAccountTypeTo = AgentSummaryData.wAccountType,
                        //    wUpdBy = base.UpdateUserRid ?? 0,
                        //    wUpdDt = DateTime.UtcNow.AddHours(8),
                        //    wStatus = '-',
                        //    wNormalCount = 0,
                        //    wStarCount = 0,
                        //    wKingCount = 0,
                        //    wRollingAmt = 0,
                        //    wIsManual = 'Y'
                        //};

                        AgentDtlResult.wAgentType = AgentSummaryData.wAgentType;
                        //AgentDtlResult.wAccountType = AgentSummaryData.wAccountType;
                        AgentDtlResult.wNickName = AgentSummaryData.wNickName;
                        //2020-04-14_10:52:11 查數易-->編輯資訊 Fix 更新戶口時，沒有傳經手人
                        AgentDtlResult.wUpdBy = base.UpdateUserRid ?? 0;
                        AgentDtlResult.wUpdDt = DateTime.UtcNow.AddHours(8);

                        if (_usrSMSTelChangeList.Count() > 0) {
                            _usrSMSTelChangeList.ForEach(q => q.wUpdBy = base.UpdateUserRid);
                            _usrSMSTelChangeList.ForEach(q => q.wUpdDt = DateTime.UtcNow.AddHours(8));
                        }

                        if (_usrSMSGroupChangeList.Count() > 0) {
                            _usrSMSGroupChangeList.ForEach(q => q.wUpdBy = base.UpdateUserRid ?? 0);
                            _usrSMSGroupChangeList.ForEach(q => q.wUpdDt = DateTime.UtcNow.AddHours(8));
                        }

                        var _rtn = await __repository.SetAgent(
                         new List<GetAgent_ByKeyResult>() { AgentDtlResult },
                         _usrSMSTelChangeList,
                         new List<GetUsrSMSGroupSetResult>(UsrSMSGroupSet.GetChange()),
                         //new List<GetAgentAccountTypeTranV2LstResult>() { _AgentAccountTypeLog },
                         new List<GetAgentAccountTypeTranV2LstResult>() { },
                     'U', new List<GetTranLogDetailResult> { });
                        if (_rtn.msg == "OK") {

                            ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                            //SMS

                            //OP#16387編輯資訊加權限可修改不活躍戶口幕佬資料 20180315 
                            //  if (isSendSMS) {
                            if (isSendSMS && ((!CheckRoleFunctionByActionType("NOTSENDSMS") && AgentDtlResult.wStatus == 'I') || AgentDtlResult.wStatus == 'A')) {
                                List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                                Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                                _smsModel.wAgentCodeIn = AgentDtlResult.wAgentCodeIn;
                                _smsModel.SMSType = SMSTemplateType.SMS_AGENTTYPE;
                                _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                                _smsModel.ActionType = 'I';
                                _smsModel.RowID = AgentDtlResult.RowID;

                                Share.Models.SMS.SMSAgentUpdateModel _smsTmp = new Share.Models.SMS.SMSAgentUpdateModel();
                                _smsTmp.wAgentCode = AgentDtlResult.wAgentCode;
                                _smsTmp.wAgentCName = AgentDtlResult.wCName;
                                _smsTmp.wAgentEName = AgentDtlResult.wEName;
                                //_smsTmp.wType = AgentDtlResult.wType;
                                _smsTmp.wChangedContent = _contentChangeStr;
                                _smsTmp.wCageCName = LoginInfo.wCageCName;
                                _smsTmp.wCageEName = LoginInfo.wCageEName;
                                _smsTmp.wCurDateTime = AgentDtlResult.wUpdDt ?? DateTime.UtcNow.AddHours(8);
                                _smsModel.pAgnetUpdateModel = _smsTmp;
                                _smsModel.pUpdBy = base.UpdateUserRid ?? 0;

                                smsModelList.Add(_smsModel);
                                BaseSetSMS(smsModelList);
                            }

                            base.Run_CloseCommand(PopupResultType.Success);
                        } else {
                            AgentSummaryData.wNickName = _oldNickName;
                            AgentSummaryData.wAgentType = _oldAgentType;

                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                        }

                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _msg);
                    }

                }
            } finally {
                IsBusy = false;
            }
        }

        private void UcNationVMCountry_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "EnteredCountry") {
                if (UcNationVM.EnteredCountry != null && AgentDtlResult != null && AgentDtlResult != null) {
                    if (UcNationVM.EnteredCountry.wCountryCode != "CHN") {
                        AgentExtByAgentCodeIn.wProvinceCode = "";
                        AgentExtByAgentCodeIn.wProvinceDesc = "";
                        //AgentDtlResult.wProvince = "";
                        //AgentDtlResult.wProvinceDesc = "";
                        AgentExtByAgentCodeIn.wCityCode = "";
                        AgentExtByAgentCodeIn.wCityDesc = "";
                        AgentExtByAgentCodeIn.wCountyCode = "";
                        AgentExtByAgentCodeIn.wCountyDesc = "";

                    }

                    AgentDtlResult.wNationality = UcNationVM.EnteredCountry.wCountryCode ?? "";
                }
            }
        }

        private void UcMDBossNationVMCountry_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "EnteredCountry") {
                if (UcMDBossNationVM.EnteredCountry != null && AgentDtlResult != null && AgentDtlResult != null) {
                    if (UcMDBossNationVM.EnteredCountry.wCountryCode != "CHN") {
                        AgentExtByAgentCodeIn.wMDBossProvinceCode = "";
                        AgentExtByAgentCodeIn.wMDBossProvinceDesc = "";
                        AgentExtByAgentCodeIn.wMDBossCityCode = "";
                        AgentExtByAgentCodeIn.wMDBossCityDesc = "";
                        AgentExtByAgentCodeIn.wMDBossCountyCode = "";
                        AgentExtByAgentCodeIn.wMDBossCountyDesc = "";
                    }

                }
            }
        }

        private void LoadCountryLst() {
            CountryList = new List<CountryCodeModel>(SysInfo.CountryCode);
        }

        private void OnAgentType_Agent_SelectionChangedCommand() {
            //OP#12731 - 代理,玩家及股東級別
            //if (AgentSummaryData.wCapitalAmt > 0) {
            //    AccountTypeLst = Share.Global.OptionLst.AgentAccountTypeLst.ShareOptions;
            //} else if (AgentSummaryData.wAgentType == "AGENT") {
            //    AccountTypeLst = Share.Global.OptionLst.AgentAccountTypeLst.AgentOptions;
            //} else {
            //    AccountTypeLst = Share.Global.OptionLst.AgentAccountTypeLst.GamblersOptions;
            //}

            //if (!AccountTypeLst.Any(x => x.Key == AgentSummaryData.wAccountType)) {
            //    AgentSummaryData.wAccountType = string.Empty;
            //}
        }

        //OP#16387編輯資訊加權限可修改不活躍戶口幕佬資料  20180315
        private bool CheckRoleFunctionByActionType(string actionType) {
            bool b = false;
            if (LoginInfo.RoleFunctionList != null) {
                if (LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == FunctionCd && q.wActionType == actionType).Any()) {
                    b = LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == FunctionCd && q.wActionType == actionType).FirstOrDefault().wStatus == 'A';
                }

            }
            return b;
        }


        private void UpdateAgentAccountType() {
            /* OP#35351, R#7091 [新會籍] 在編輯資訊內計算會籍/轉換身份需要在新查易內新增記錄 */
            GetAgentAccTypeLogRt _rt = new GetAgentAccTypeLogRt();
            _rt.pAgentCodeIn = AgentSummaryData.wAgentCodeIn;
            _rt.pTop = 1;
            _rt.pYearMth = DateTime.Now.ToString("yyyyMM");
            _rt.pHasUpdate = null;
            _rt.pUpdDataAction = string.Empty;
            _rt.pFromDT = DateTime.MinValue;
            _rt.pToDT = DateTime.MaxValue;

            GetAgentAccTypeLogRp _rp = __repository.GetAgentAccTypeLog(_rt);
            if (_rp.msg == "OK") {
                if (_rp.wLst != null && _rp.wLst.Length >= 1) {
                    PopupPage();
                } else {
                    Check_ActionCodeProcess("UPDATE", new ModelBase(), ViewModelCode.AGENTEXT);
                }
            } else {
                ShowMessage(DialogType.Error, _rp.msg);
            }
            /* OP#35351, R#7091 [新會籍] 在編輯資訊內計算會籍/轉換身份需要在新查易內新增記錄 END */
        }


        private async void PopupPage() {
            SetProcessManualAgentAccountTypeV4Result _result = new SetProcessManualAgentAccountTypeV4Result();
            CreatePopup(typeof(RollsMary.Agent.View.Popup.PopupAgentAccountTypeLogConfirmView), "POPUPAGENTACCOUNTTYPELOG", new ModelBase() { bData = _result, bType = "Y" });
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pFunctionCd == "POPUPAGENTACCOUNTTYPELOG" && pRtnType == PopupResultType.Success) {
                Check_ActionCodeProcess("UPDATE", new ModelBase(), ViewModelCode.AGENTEXT);
            }
        }
        #endregion

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            if (pFunctionCd == ViewModelCode.AGENTEXT) {
                try {
                    //OP#34846  FEATURE [新會籍] 尊悅條件更新 
                    ParamJsonModel pJson = new ParamJsonModel() {
                        pDate = DateTime.UtcNow.AddHours(8),
                        TestModel = 0,
                        UpdDataSource = "AgentExtViewModel",
                        UpdDataAction = "MANUAL_RECAL",
                        UpdDataTableName = "",
                        UpdDataTableRid = 0,
                        //Remark = Lang.txtUpdateAccountType,
                        Remark = "因改變身份而更新了會籍級別", //2021-02-24 OP#35351
                        SysRemark = "#RF106 手動計算會籍",
                        UpdBy = base.UpdateUserRid ?? 0,
                        ReturnResultSet = "Y"
                    };
                    var _rp = __repository.ImmediatelyAgentAccountTypeUpDownV4(new ImmediatelyAgentAccountTypeUpDownV4Rt { pAgentList = AgentSummaryData.wAgentCodeIn, pJsonData = pJson });
                    if (_rp.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    } else {
                        ShowMessage(DialogType.Error, _rp.msg);
                    }
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);
                }
            }

        }
    }
}
