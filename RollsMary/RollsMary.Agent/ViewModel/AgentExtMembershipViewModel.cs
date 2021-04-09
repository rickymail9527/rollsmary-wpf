using GalaSoft.MvvmLight.CommandWpf;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Models.SMS;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel {
    public class AgentExtMembershipViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            if (__UcNationVM != null) {
                __UcNationVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentExtMembershipViewModel>(TypeKey);
        }

        #region properties
        private IAgentRepository __repository;
        private char _actionType = 'U';

        public AgentExtMembershipViewModel(IAgentRepository pRepository) {
            __repository = pRepository;
        }

        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentCodeVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (_UcAgentCodeVM == null) {
                    _UcAgentCodeVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                }
                return _UcAgentCodeVM;
            }
        }


        #endregion

        #region ICommand

        private ICommand __editMethodCommand;
        public ICommand EditMethodCommand {
            get {
                if (__editMethodCommand == null) {
                    __editMethodCommand = new RelayCommand<object>((param) => this.OnEditMethodCommand(param));
                }

                return __editMethodCommand;
            }
        }

        private ICommand __saveMethodCommand;
        public ICommand SaveMethodCommand {
            get {
                if (__saveMethodCommand == null) {
                    __saveMethodCommand = new RelayCommand<object>((param) => this.OnSaveMethodCommand(param));
                }

                return __saveMethodCommand;
            }
        }

        private ICommand __addMethodCommand;
        public ICommand AddMethodCommand {
            get {
                if (__addMethodCommand == null) {
                    __addMethodCommand = new RelayCommand(() => this.OnAddMethodCommand(), () => true);
                }

                return __addMethodCommand;
            }
        }

        //OP#17327 修改戶口記錄里的會籍部搬到查數易 20180320 
        public RelayCommand<object> __ChangeAddressCommand = null;
        public RelayCommand<object> ChangeAddressCommand {
            get {
                if (__ChangeAddressCommand == null) {
                    __ChangeAddressCommand = new RelayCommand<object>((param) => this.OnChangeAddressCommand(param as string));
                }
                return __ChangeAddressCommand;
            }
        }

        private RelayCommand<TextBox> _SetEmptyStringCommand = null;

        public RelayCommand<TextBox> SetEmptyStringCommand {
            get {
                if (_SetEmptyStringCommand == null) {
                    _SetEmptyStringCommand = new RelayCommand<TextBox>(
                       (tb) => this.OnSetEmptyStringCommand(tb),
                      (tb) => tb != null);
                }
                return _SetEmptyStringCommand;
            }
        }


        #endregion

        #region Getter and Setter

        private GetAgentExtByAgentCodeInResult _AgentExtByAgentCodeIn;
        public GetAgentExtByAgentCodeInResult AgentExtByAgentCodeIn { get { return _AgentExtByAgentCodeIn; } set { Set(() => AgentExtByAgentCodeIn, ref _AgentExtByAgentCodeIn, value); } }

        private GetAgentExtByAgentCodeInResult _tmpAgentExtByAgentCodeIn;
        public GetAgentExtByAgentCodeInResult tmpAgentExtByAgentCodeIn { get { return _tmpAgentExtByAgentCodeIn; } set { Set(() => tmpAgentExtByAgentCodeIn, ref _tmpAgentExtByAgentCodeIn, value); } }

        //private GetAgent_ByKeyResult __Agent_ByKeyData = new GetAgent_ByKeyResult();
        //public GetAgent_ByKeyResult Agent_ByKeyData {
        //    get {
        //        if (__Agent_ByKeyData == null)
        //            __Agent_ByKeyData = new GetAgent_ByKeyResult();

        //        return __Agent_ByKeyData;
        //    }
        //    private set {
        //        Set(() => Agent_ByKeyData, ref __Agent_ByKeyData, value);
        //    }
        //}

        private GetAgent_ByKeyResult _agentDtlResult;

        public GetAgent_ByKeyResult AgentDtlResult {
            get {
                //if (_agentDtlResult == null) {
                //    _agentDtlResult = new GetAgent_ByKeyResult();
                //    _agentDtlResult.PropertyChanged += AgentDtlResult_PropertyChanged;
                //}
                return _agentDtlResult;
            }
            set {
                Set(() => AgentDtlResult, ref _agentDtlResult, value);
            }
        }

        private GetAgentExtByAgentCodeInResult _agentExtResult_ORG;

        public GetAgentExtByAgentCodeInResult AgentExtResult_ORG {
            get { return _agentExtResult_ORG; }
            set {
                Set(() => AgentExtResult_ORG, ref _agentExtResult_ORG, value);
            }
        }


        private DataList<GetAgentContactMethodLstByAgentResult> _AgentContactMethodList = new DataList<GetAgentContactMethodLstByAgentResult>();
        public DataList<GetAgentContactMethodLstByAgentResult> AgentContactMethodList { get { return _AgentContactMethodList; } set { Set(() => AgentContactMethodList, ref _AgentContactMethodList, value); } }

        private ObservableCollection<mLookupModel> _overseasAreaList;

        public ObservableCollection<mLookupModel> OverseasAreaList {
            get { return _overseasAreaList; }
            set {
                Set(() => OverseasAreaList, ref _overseasAreaList, value);
            }
        }

        private ObservableCollection<CountryCodeModel> _countryList;

        public ObservableCollection<CountryCodeModel> CountryList {
            get { return _countryList; }
            set {
                Set(() => CountryList, ref _countryList, value);
            }
        }

        private DataList<GetUsrSMSTel_ByUserResult> __OrgUsrSMSTel_ByUser;

        public DataList<GetUsrSMSTel_ByUserResult> OrgUsrSMSTel_ByUser {
            get { return __OrgUsrSMSTel_ByUser; }
            set {
                Set(() => OrgUsrSMSTel_ByUser, ref __OrgUsrSMSTel_ByUser, value);
            }
        }

        private ObservableCollection<mLookupModel> _agentTypeList;

        public ObservableCollection<mLookupModel> AgentTypeList {
            get { return _agentTypeList; }
            set {
                Set(() => AgentTypeList, ref _agentTypeList, value);
            }
        }

        private ObservableCollection<mLookupModel> _agentAcctTypeList;

        public ObservableCollection<mLookupModel> AgentAcctTypeList {
            get { return _agentAcctTypeList; }
            set {
                Set(() => AgentAcctTypeList, ref _agentAcctTypeList, value);
            }
        }

        private ObservableCollection<mLookupModel> _agentAppliedByList;

        public ObservableCollection<mLookupModel> AgentAppliedByList {
            get { return _agentAppliedByList; }
            set {
                Set(() => AgentAppliedByList, ref _agentAppliedByList, value);
            }
        }
        private ObservableCollection<GetAgentLangResult> _agentLangList;

        public ObservableCollection<GetAgentLangResult> AgentLangList {
            get { return _agentLangList; }
            set {
                Set(() => AgentLangList, ref _agentLangList, value);
            }
        }
        private ObservableCollection<mLookupModel> _writtenLangList;

        public ObservableCollection<mLookupModel> WrittenLangList {
            get { return _writtenLangList; }
            set {
                Set(() => WrittenLangList, ref _writtenLangList, value);
            }
        }

        private ObservableCollection<mLookupModel> _contactMethodList;

        public ObservableCollection<mLookupModel> ContactMethodList {
            get { return _contactMethodList; }
            set {
                Set(() => ContactMethodList, ref _contactMethodList, value);
            }
        }


        private ObservableCollection<GetAgentExistsResult> _agentExistsList;
        public ObservableCollection<GetAgentExistsResult> AgentExistsList {
            get { return _agentExistsList; }
            set {
                Set(() => AgentExistsList, ref _agentExistsList, value);
            }
        }

        private ObservableCollection<mLookupModel> _professionList;

        public ObservableCollection<mLookupModel> ProfessionList {
            get { return _professionList; }
            set {
                Set(() => ProfessionList, ref _professionList, value);
            }
        }

        private ObservableCollection<mLookupModel> _sourceOfFundList;

        public ObservableCollection<mLookupModel> SourceOfFundList {
            get { return _sourceOfFundList; }
            set {
                Set(() => SourceOfFundList, ref _sourceOfFundList, value);
            }
        }

        private List<Option> __agentAccountTypeLst;
        public List<Option> AgentAccountTypeLst {
            //OP#12731 - 代理,玩家及股東級別
            //20180130 - 將不會上Live因此Comment
            //get { return __agentAccountTypeLst; }
            //set {
            //    Set(() => AgentAccountTypeLst, ref __agentAccountTypeLst, value);
            //}
            get {
                return Share.Global.OptionLst.AgentAccountTypeLst.Options_AccountTypeAll.ToList();
            }
        }

        private UcNationViewModel __UcNationVM;

        public UcNationViewModel UcNationVM {
            get {
                if (__UcNationVM == null) {
                    __UcNationVM = new UcNationViewModel();
                    __UcNationVM.PropertyChanged += UcNationVMCountry_PropertyChanged;
                }
                return __UcNationVM;
            }
        }

        public object __orgAgent = new GetAgent_ByKeyResult();

        private string AgentNation = string.Empty;
        private string _paramIn_AgentCodeIn = string.Empty;

        private string _overseasTimesOthers = null;

        public string OverseasTimesOthers {
            get {
                return _overseasTimesOthers;
            }
            set {
                if (_overseasTimesOthers != value) {
                    Set(() => OverseasTimesOthers, ref _overseasTimesOthers, value);
                }
            }
        }

        private string __wAccountType_Org;

        public string wAccountType_Org {
            get { return __wAccountType_Org; }
            set {
                Set(() => wAccountType_Org, ref __wAccountType_Org, value);
            }
        }

        private string __wRelation;

        public string wRelation {
            get { return __wRelation; }
            set {
                Set(() => wRelation, ref __wRelation, value);
                HasRelation = wRelation == "F" ? false : true;
            }
        }

        private bool _sendSMS = true;
        public bool IsSendSMS {
            get { return _sendSMS; }
            set {
                Set(() => IsSendSMS, ref _sendSMS, value);
            }
        }

        //rbYes,rbNo
        private bool __HasRelation;

        public bool HasRelation { get { return __HasRelation; } set { Set(() => HasRelation, ref __HasRelation, value); } }


        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTEXTMEMBERSHIPDTL;
            SetDtlTitleName(Lang.txtAgentExtMembership);
            TitleName = string.Format("{0} - {1}", Lang.txtAgentDtl, Lang.txtAgentExtMembership);
            ModuleTitle = Lang.txtAgentExtMembership;

            base.Set_ViewModel();
        }

        public override void Preload() {
            //OP#17327 修改戶口記錄里的會籍部搬到查數易 20180320 
            if (ParamIn.bData is GetAgent_ByKeyResult && ParamIn.bData != null) {
                //Data Binding
                _paramIn_AgentCodeIn = ((GetAgent_ByKeyResult)ParamIn.bData).wAgentCodeIn;
            } else if (ParamIn.bData is GetAgentSummaryResult && ParamIn.bData != null) {
                _paramIn_AgentCodeIn = ((GetAgentSummaryResult)ParamIn.bData).wAgentCodeIn;

            }

            if (_paramIn_AgentCodeIn != null) {
                LoadAgentExt();
                LoadMethodLst();
                LoadAgent();
                LoadAgentLangLst();
                LoadCountryLst();
                LoadUsrSMSTel_ByUser();
            }


            base.Preload();
        }



        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
            if (pRtnType == PopupResultType.Success) {
                if (pFunctionCd == ViewModelCode.POPUPADDRESS) {
                    if (pRtn.bData is PopupAddressModel) {
                        PopupAddressModel _data = (PopupAddressModel)pRtn.bData;
                        switch (_data.AddressType) {
                            case AddressType.BirthNationality:
                                AgentDtlResult.wProvince = _data.wCode;
                                AgentDtlResult.wProvinceDesc = _data.wCName;
                                break;
                            case AddressType.PlaceOfIssue:
                                AgentExtByAgentCodeIn.wPlaceOfIssue = _data.wCode;
                                AgentExtByAgentCodeIn.wPlaceOfIssueDesc = _data.wCName;
                                break;
                            case AddressType.Address:
                                AgentDtlResult.wAddress = _data.wCName;
                                break;
                        }
                    }
                }
            }
        }


        #endregion

        #region private functions

        private void LoadAgentExt() {

            //Load mAgentExt
            GetAgentExtByAgentCodeInRt _rt = new GetAgentExtByAgentCodeInRt() {
                pAgentCodeIn = _paramIn_AgentCodeIn
            };
            GetAgentExtByAgentCodeInRp _u = __repository.GetAgentExtByAgentCodeIn(_rt);
            if (_u.msg == "OK") {
                UcAgentCodeVM.IsPopup = false;
                UcAgentCodeVM.Vis_AgentRemark = false;
                UcAgentCodeVM.wAgentCodeIn = _paramIn_AgentCodeIn;//ParamIn.bAgentCodeIn;
                AgentExtResult_ORG = (GetAgentExtByAgentCodeInResult)Share.Utils.CloneObject(_u.wLst.FirstOrDefault());

                if (_u.wLst.Any()) {
                    AgentExtByAgentCodeIn = _u.wLst.FirstOrDefault();
                    _actionType = 'U';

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
                        wIsNewsSubscripted = 'N',
                        wIsIntroSunChat = 'N',
                        wIsOnDontDisturbList = 'N'
                    };
                    _actionType = 'I';
                }

            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }


        }

        private async void LoadAgent() {
            try {
                IsBusy = true;
                GetAgent_ByKeyRp _rp = await __repository.GetAgent_ByKey(null, _paramIn_AgentCodeIn);

                if (_rp != null) {
                    if (_rp.msg == "OK" && _rp.wResult != null) {
                        AgentDtlResult = _rp.wResult;
                        __wAccountType_Org = _rp.wResult.wAccountType;
                        Share.Utils.CopyClassProperties(_rp.wResult, ref __orgAgent);
                        AgentNation = AgentDtlResult.wNationality;

                        UcNationVM.LoadNationData(
                            AgentNation,
                            AgentExtByAgentCodeIn == null ? string.Empty : AgentExtByAgentCodeIn.wProvinceCode,
                            AgentExtByAgentCodeIn == null ? string.Empty : AgentExtByAgentCodeIn.wCityCode,
                            AgentExtByAgentCodeIn == null ? string.Empty : AgentExtByAgentCodeIn.wCountyCode);

                        HasRelation = !String.IsNullOrEmpty(AgentDtlResult.wRelation) || !String.IsNullOrEmpty(AgentDtlResult.wRelativeName) || !String.IsNullOrEmpty(AgentDtlResult.wRelativeDepartment);
                        wRelation = HasRelation ? "T" : "F";
                        if (AgentNation == "CHN") { UcNationVM.VisDetail = Visibility.Visible; } else { UcNationVM.VisDetail = Visibility.Collapsed; }
                        LoadLookup();
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\r\n" + _rp.msg);
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\r\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadMethodLst() {
            GetAgentContactMethodLstByAgentRt _rt = new GetAgentContactMethodLstByAgentRt() {
                pAgentCodeIn = _paramIn_AgentCodeIn,
                pLangCd = LoginInfo.wUsrSysLang,
                pPageSize = 999,
                pPageNum = 1
            };
            GetAgentContactMethodLstByAgentRp _rp = __repository.GetAgentContactMethodLstByAgent(_rt);

            if (_rp != null) {
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        AgentContactMethodList = new DataList<GetAgentContactMethodLstByAgentResult>(_rp.wLst);
                        foreach (var item in AgentContactMethodList) {
                            item.IsShowEditBtn = true;
                            item.IsShowSaveBtn = false;
                        }
                    } else {
                        AgentContactMethodList = new DataList<GetAgentContactMethodLstByAgentResult>();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            }
        }


        private async void LoadUsrSMSTel_ByUser() {
            GetUsrSMSTel_ByUserRp _rp = await __repository.GetUsrSMSTel_ByUserAsync(new GetUsrSMSRt() {
                pAgentCodeIn = _paramIn_AgentCodeIn
            });

            if (_rp.msg == "OK") {
                if (_rp.wLst != null) {
                    OrgUsrSMSTel_ByUser = new DataList<GetUsrSMSTel_ByUserResult>(_rp.wLst.Where(w => w.wSMSGrp.StartsWith("SMS_")).ToList());
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }
        }

        private async void LoadAgentLangLst() {
            try {
                GetAgentLangRp _rp = await __repository.GetAgentLang();
                if (_rp != null) {
                    if (_rp.msg == "OK") {
                        AgentLangList = new ObservableCollection<GetAgentLangResult>(_rp.wLst);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void LoadLookup() {

            OverseasAreaList = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "ACCT_AREA" && x.wCode != "OTHERS" && x.wLang == SysInfo.LANGUAGE).OrderBy(q => q.wSeqNo));
            AgentTypeList = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "AGENTTYPE" && x.wLang == SysInfo.LANGUAGE).OrderBy(q => q.wSeqNo));

            AgentAcctTypeList = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "ACCT_APPTYPE" && x.wLang == SysInfo.LANGUAGE).OrderBy(q => q.wSeqNo));
            AgentAcctTypeList.Insert(0, new mLookupModel() { wType = "ACCT_APPTYPE", wSeqNo = -1, wCode = "", wTitle = "" });

            AgentAppliedByList = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "ACCT_APPLIEDBY" && x.wLang == SysInfo.LANGUAGE).OrderBy(q => q.wSeqNo));
            AgentAppliedByList.Insert(0, new mLookupModel() { wType = "ACCT_APPLIEDBY", wSeqNo = -1, wCode = "", wTitle = "" });

            WrittenLangList = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "ACCT_WRITTEN" && x.wLang == SysInfo.LANGUAGE).OrderBy(q => q.wSeqNo));
            WrittenLangList.Insert(0, new mLookupModel() { wType = "ACCT_WRITTEN", wSeqNo = -1, wCode = "", wTitle = "" });

            ContactMethodList = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "ACCT_COMMU" && x.wLang == SysInfo.LANGUAGE).OrderBy(q => q.wSeqNo));
            ContactMethodList.Insert(0, new mLookupModel() { wType = "ACCT_COMMU", wSeqNo = -1, wCode = "", wTitle = "" });

            ProfessionList = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "ROLI_PROFESSION" && x.wLang == "CHN_T").OrderBy(q => q.wSeqNo));
            ProfessionList.Insert(0, new mLookupModel() { wType = "ROLI_PROFESSION", wSeqNo = -1, wCode = "", wTitle = "" });

            SourceOfFundList = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "ROLI_SOURCE_OF_FUND" && x.wLang == "CHN_T").OrderBy(q => q.wSeqNo));
            SourceOfFundList.Insert(0, new mLookupModel() { wType = "ROLI_SOURCE_OF_FUND", wSeqNo = -1, wCode = "", wTitle = "" });

            // IsNewFormatAgentCodeLineGrpVList = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "CHK_AGENTCODE" && x.wCode == "V"));

            List<string> _areasList = (AgentDtlResult.wOverseasArea ?? "").Split(',').ToList();
            foreach (string _a in _areasList) {
                foreach (mLookupModel _lu in OverseasAreaList) {
                    if (_a.Contains("OTHERS")) {
                        OverseasTimesOthers = _a.Replace("OTHERS|", "").Replace("|", "");
                    } else if (_lu.wCode == _a) {
                        _lu.wIsSelected = true;
                    }
                }
            }
        }

        private void LoadCountryLst() {
            CountryList = new ObservableCollection<CountryCodeModel>(SysInfo.CountryCode);
        }

        private void OnChangeAddressCommand(string pAddressType) {
            if (pAddressType == null)
                return;

            switch (pAddressType) {
                case "BIRTHNATIONALITY":
                    if (AgentDtlResult.wNationality == "CHN") {
                        ModelBase _bparam = new ModelBase() {
                            bData = new PopupAddressModel {
                                AddressType = AddressType.BirthNationality,
                                //wCode = AgentDtlResult.wProvince ?? "",
                                //wCName = AgentDtlResult.wProvinceDesc ?? "",
                                //wCountryCode = AgentDtlResult.wNationality ?? ""
                                wCode = UcNationVM.EnteredProvince.wCountryCode ?? "",
                                wCName = UcNationVM.EnteredProvince.wCName ?? "",
                                wCountryCode = UcNationVM.EnteredCountry.wCountryCode ?? ""
                            },
                            bFunctionCd = ViewModelCode.POPUPADDRESS
                        };
                        CreatePopup(typeof(RollsMary.Base.View.Popup.PopupAddressView), "ChangeProvince", _bparam);
                    }
                    break;
                case "PLACEOFISSUE":
                    ModelBase _iparam = new ModelBase() {
                        bData = new PopupAddressModel {
                            AddressType = AddressType.PlaceOfIssue,
                            wCode = AgentExtByAgentCodeIn.wPlaceOfIssue ?? "",
                            wCName = AgentExtByAgentCodeIn.wPlaceOfIssueDesc ?? "",
                            wCountryCode = ""
                        },
                        bFunctionCd = ViewModelCode.POPUPADDRESS
                    };
                    CreatePopup(typeof(RollsMary.Base.View.Popup.PopupAddressView), "ChangePlaceOfIssue", _iparam);
                    break;
                case "ADDRESS":
                    ModelBase _aparam = new ModelBase() {
                        bData = new PopupAddressModel {
                            AddressType = AddressType.Address,
                            wCName = AgentDtlResult.wAddress,
                            //wCountryCode = AgentDtlResult.wNationality ?? ""
                            wCountryCode = UcNationVM.EnteredCountry.wCountryCode ?? ""
                        },
                        bFunctionCd = ViewModelCode.POPUPADDRESS
                    };
                    CreatePopup(typeof(RollsMary.Base.View.Popup.PopupAddressView), "ChangeAddress", _aparam);
                    break;
            }
        }

        private void OnSetEmptyStringCommand(TextBox tb) {
            if (!HasRelation)
                tb.Text = String.Empty;
        }

        // fix bug OP#17327 修改戶口記錄里的會籍部搬到查數易
        public override bool Before_SaveCommand() {

            if (AgentDtlResult == null || OverseasAreaList == null) {
                return false;
            }
            if (string.IsNullOrEmpty(AgentDtlResult.wAgentCode) || string.IsNullOrEmpty(AgentDtlResult.wCName)) {
                ShowMessage(DialogType.Error, Lang.global_msgMissData + ": " + Lang.wAgentCode + ", " + Lang.wCName);
                return false;
            }

            if (AgentDtlResult.wStatus == 'I' || AgentDtlResult.wStatus == 'T') {
                ShowMessage(DialogType.Error, Lang.msgCannotSaveInactiveAndTerminate);
                return false;
            }

            if (string.IsNullOrEmpty(AgentDtlResult.wAccountType)) {
                ShowMessage(DialogType.Error, Lang.statusPlsSelect + Lang.wAccountType);
                return false;
            }


            if (!Check_AgentNickname(AgentDtlResult.wNickName)) {
                ShowMessage(DialogType.Error, Lang.msgAgent_Nickname_Error);
                return false;
            }

            if (AgentExtByAgentCodeIn.wProfessionCode == "OTHERS" && string.IsNullOrEmpty(AgentExtByAgentCodeIn.wProfessionRemark)) {
                ShowMessage(DialogType.Error, Lang.global_msgMissData + ": " + Lang.wOccupation + Lang.global_txtRemark);
                return false;
            }

            if (AgentExtByAgentCodeIn.wSourceOfFundCode == "OTHERS" && string.IsNullOrEmpty(AgentExtByAgentCodeIn.wSourceOfFundRemark)) {
                ShowMessage(DialogType.Error, Lang.global_msgMissData + ": " + Lang.wSourceOfFund_Roli + Lang.global_txtRemark);
                return false;
            }

            return base.Before_SaveCommand();
        }

        private async void SaveData() {
            string _msg = "";

            //OP#17327 修改戶口記錄里的會籍部搬到查數易 20180320 
            if (AgentExtByAgentCodeIn != null) {
                if (UcNationVM.EnteredProvince != null) {
                    AgentExtByAgentCodeIn.wProvinceCode = UcNationVM.EnteredProvince.wCountryCode ?? "";

                }
                if (UcNationVM.EnteredCounty != null) {
                    AgentExtByAgentCodeIn.wCountyCode = UcNationVM.EnteredCounty.wCountryCode ?? "";

                }
                if (UcNationVM.EnteredCity != null) {
                    AgentExtByAgentCodeIn.wCityCode = UcNationVM.EnteredCity.wCountryCode ?? "";
                }
            }
            List<GetAgentExtByAgentCodeInResult> _tempResult = new List<GetAgentExtByAgentCodeInResult>();
            _tempResult.Add(AgentExtByAgentCodeIn);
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
                SetAgentExtRt _rt = new SetAgentExtRt() { pData = _tempResult.ToArray(), bActionType = _actionType };
                _msg = await __repository.SetAgentExt(_rt);
                SaveAgentData();

                if (_msg != "OK")
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _msg);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _msg);
            }
        }

        private async void SaveAgentData() {
            var selectedAreas = OverseasAreaList.Where(x => x.wIsSelected == true);
            string _bindingSunAppTel = string.Empty;
            string _newProvince = string.Empty;
            string _newCity = string.Empty;

            string _selectedAreas = string.Join(",", selectedAreas.Select(s => s.wCode));
            _selectedAreas += (!string.IsNullOrEmpty(OverseasTimesOthers)) ? ((!string.IsNullOrEmpty(_selectedAreas) ? "," : "") + "OTHERS|" + OverseasTimesOthers + "|") : "";

            // AgentDtlResult.wRelateAgentCodeIn = UcAgentCdVM1.wAgentCodeIn;
            // AgentDtlResult.wIntroducerCodeIn = UcAgentCdVM2.wAgentCodeIn;
            // AgentDtlResult.wIntroducerCodeIn2 = UcAgentCdVM3.wAgentCodeIn;
            AgentDtlResult.wOverseasArea = _selectedAreas;
            AgentDtlResult.wUpdBy = base.UpdateUserRid ?? 0;
            AgentDtlResult.wUpdDt = DateTime.UtcNow.AddHours(8);
            AgentDtlResult.wAuthBy = base.UpdateAuthRid ?? 0;
            AgentDtlResult.wUpdDt = DateTime.UtcNow.AddHours(8);
            // AgentDtlResult.wIsShareGrp = AgentDtlResult.wIsShareGrp == 'N' ? ' ' : AgentDtlResult.wIsShareGrp;
            if (UcNationVM.EnteredCountry != null) {
                AgentDtlResult.wNationality = UcNationVM.EnteredCountry.wCountryCode ?? "";
                AgentDtlResult.wNationalityDesc = UcNationVM.EnteredCountry.wCName ?? "";
            }
            IsBusy = true;
            try {
                //  List<GetUsrSMSTel_ByUserResult> _usrSMSTelChangeList = UsrSMSTel_ByUser.GetChange().ToList();

                GetAgentAccountTypeTranV2LstResult _agentAccountType = new GetAgentAccountTypeTranV2LstResult {
                    RowID = 0,
                    wDate = DateTime.UtcNow.AddHours(8),
                    wAgentCodeIn = AgentDtlResult.wAgentCodeIn,
                    wAccountTypeFm = __wAccountType_Org == null ? string.Empty : __wAccountType_Org,
                    wAccountTypeTo = AgentDtlResult.wAccountType,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wUpdDt = DateTime.UtcNow.AddHours(8),
                    wStatus = '-',
                    wNewStarCount = 0,
                    wPopStarCount = 0,
                    wStarCount = 0,
                    wKingCount = 0,
                    wRollingAmt = 0,
                    wIsManual = 'Y'
                };

                var _rtn = await __repository.SetAgent(
                     new List<GetAgent_ByKeyResult>() { AgentDtlResult },
                      new List<GetUsrSMSTel_ByUserResult>(),
                     new List<GetUsrSMSGroupSetResult>(),
                     new List<GetAgentAccountTypeTranV2LstResult>() { _agentAccountType },
                     'U',
                     new List<GetTranLogDetailResult> { });
                if (_rtn.msg == "OK") {
                    if (UcNationVM.EnteredProvince != null) {
                        AgentExtByAgentCodeIn.wProvinceCode = UcNationVM.EnteredProvince.wCountryCode;

                        _rtn.wResult.wProvince = UcNationVM.EnteredProvince.wCountryCode;
                        _rtn.wResult.wProvinceDesc = UcNationVM.EnteredProvince.wCName;
                        _newProvince = UcNationVM.EnteredProvince.wCountryCode;
                        //AgentExtByAgentCodeIn.wProvinceDesc = UcNationVM.EnteredProvince.wCName;
                    }
                    if (UcNationVM.EnteredCounty != null) {
                        AgentExtByAgentCodeIn.wCountyCode = UcNationVM.EnteredCounty.wCountryCode;

                        _rtn.wResult.wCounty = UcNationVM.EnteredCounty.wCountryCode;
                        _rtn.wResult.wCountyDesc = UcNationVM.EnteredCounty.wCName;

                        //AgentExtByAgentCodeIn.wCountyDesc = UcNationVM.EnteredCounty.wCName;
                    }
                    if (UcNationVM.EnteredCity != null) {
                        AgentExtByAgentCodeIn.wCityCode = UcNationVM.EnteredCity.wCountryCode;
                        //AgentExtByAgentCodeIn.wCityDesc = UcNationVM.EnteredCity.wCName;

                        _rtn.wResult.wCity = UcNationVM.EnteredCity.wCountryCode;
                        _rtn.wResult.wCityDesc = UcNationVM.EnteredCity.wCName;
                        _newCity = UcNationVM.EnteredCity.wCountryCode;

                        // AgentExtByAgentCodeIn.wCityDesc = UcNationVM.EnteredCity.wCName;
                    }

                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand(PopupResultType.Success);
                    //Set_CommandEnable(CommandLst.SaveCommand, true);

                    if (PageActionType == ActionType.EDIT && _rtn.wResult != null && __orgAgent != null && LoginInfo.wLineGrp == "" && AgentDtlResult.wAuthIdentity != "MDBOSS") {
                        GetAgent_ByKeyResult _newAgent = _rtn.wResult;
                        GetAgent_ByKeyResult _oldAgent = __orgAgent as GetAgent_ByKeyResult;
                        string _fromValue, _toValue;
                        string _contentChangeStr = "";
                        _contentChangeStr += Environment.NewLine;

                        if (_oldAgent.wNickName != _newAgent.wNickName) {
                            _contentChangeStr += "<wtxtAgentNickName> \r\n<wtxtFr> " + _oldAgent.wNickName + " <wtxtChangeTo> " + _newAgent.wNickName + Environment.NewLine;
                        }

                        if (_oldAgent.wNationality != _newAgent.wNationality) {
                            _fromValue = _countryList.Where(q => q.wCountryCode == _oldAgent.wNationality).Any() ? _countryList.Where(q => q.wCountryCode == _oldAgent.wNationality).FirstOrDefault().wCName : "";
                            _toValue = _countryList.Where(q => q.wCountryCode == _newAgent.wNationality).Any() ? _countryList.Where(q => q.wCountryCode == _newAgent.wNationality).FirstOrDefault().wCName : "";
                            _contentChangeStr += "<wtxtAgentNationality> \r\n<wtxtFr> " + _fromValue + " <wtxtChangeTo> " + _toValue + Environment.NewLine;
                        }
                        if ((AgentExtResult_ORG.wProvinceCode == null ? "" : AgentExtResult_ORG.wProvinceCode) != (_newProvince == null ? "" : _newProvince)) {
                            //_fromValue = ProvinceList.Where(q => q.wCode == _oldAgent.wProvince).Any() ? ProvinceList.Where(q => q.wCode == _oldAgent.wProvince).FirstOrDefault().wTitle : "";
                            //_toValue = ProvinceList.Where(q => q.wCode == _newAgent.wProvince).Any() ? ProvinceList.Where(q => q.wCode == _newAgent.wProvince).FirstOrDefault().wTitle : "";
                            _fromValue = AgentExtResult_ORG.wProvinceDesc;
                            _toValue = _newAgent.wProvinceDesc;
                            _contentChangeStr += "<wtxtAgentProvince> \r\n<wtxtFr> " + _fromValue + " <wtxtChangeTo> " + _toValue + Environment.NewLine;
                        }
                        if ((AgentExtResult_ORG.wCityCode == null ? "" : AgentExtResult_ORG.wCityCode) != (_newCity == null ? "" : _newCity)) {
                            _fromValue = AgentExtResult_ORG.wCityDesc;
                            _toValue = _newAgent.wCityDesc;

                            //_contentChangeStr += "<wtxtAgentCity> \r\n<wtxtFr> " + _oldAgent.wCity + " <wtxtChangeTo> " + _newAgent.wCity + Environment.NewLine;
                            _contentChangeStr += "<wtxtAgentCity> \r\n<wtxtFr> " + _fromValue + " <wtxtChangeTo> " + _toValue + Environment.NewLine;
                        }


                        if (_oldAgent.wLang1 != _newAgent.wLang1) {
                            _contentChangeStr += "<wtxtAgentLang1> \r\n<wtxtFr> " + "<wtxtAgentLang_" + _oldAgent.wLang1 + ">" + " <wtxtChangeTo> " + "<wtxtAgentLang_" + _newAgent.wLang1 + ">" + Environment.NewLine;
                        }

                        if (!string.IsNullOrEmpty(_contentChangeStr)) {
                            _contentChangeStr = _contentChangeStr.Substring(0, _contentChangeStr.Length - 2);
                        }
                        if (!string.IsNullOrEmpty(_contentChangeStr) && IsSendSMS == true) {
                            List<object> _smsResultList = new List<object>();
                            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                            _smsModel.wAgentCodeIn = AgentDtlResult.wAgentCodeIn;
                            _smsModel.SMSType = SMSTemplateType.SMS_AGENTUPD;
                            _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                            _smsModel.ActionType = 'I';

                            Share.Models.SMS.SMSAgentUpdateModel _smsTmp = new Share.Models.SMS.SMSAgentUpdateModel();
                            _smsTmp.wAgentCode = AgentDtlResult.wAgentCode;
                            _smsTmp.wAgentCName = AgentDtlResult.wCName;
                            _smsTmp.wAgentEName = AgentDtlResult.wEName;
                            _smsTmp.wType = AgentDtlResult.wType;
                            _smsTmp.wChangedContent = _contentChangeStr;
                            _smsTmp.wCageCName = LoginInfo.wCageCName;
                            _smsTmp.wCageEName = LoginInfo.wCageEName;
                            _smsTmp.wCurDateTime = AgentDtlResult.wUpdDt ?? DateTime.UtcNow.AddHours(8);
                            _smsModel.pAgnetUpdateModel = _smsTmp;
                            _smsModel.pUpdBy = base.UpdateUserRid ?? 0;

                            _smsModel.pOrgSMSTel = new List<string>();
                            _smsModel.pOrgSMSTel = OrgUsrSMSTel_ByUser.Where(m => m.wSMSGrp == "SMS_GRP_ACCOUNT").Select(s => "+" + s.wDialCode + "-" + s.wTel).ToList();

                            smsModelList.Add(_smsModel);
                            BaseSetSMS(smsModelList);
                        }
                        //可負數帳戶監控 SMS
                        if ((_oldAgent.wStoreNegative != _newAgent.wStoreNegative || (_newAgent.wStoreNegative == 'Y' && _oldAgent.wStoreNegativeAmt != _newAgent.wStoreNegativeAmt))
                            && IsSendSMS == true) {
                            List<object> _smsResultList = new List<object>();
                            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                            _smsModel.wAgentCodeIn = AgentDtlResult.wAgentCodeIn;
                            _smsModel.SMSType = SMSTemplateType.SMS_STORE_NEGATIVE;
                            _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                            _smsModel.ActionType = 'I';

                            Share.Models.SMS.SMSAgentUpdateModel _smsTmp = new Share.Models.SMS.SMSAgentUpdateModel();
                            _smsTmp.wAgentCode = AgentDtlResult.wAgentCode;
                            _smsTmp.wAgentCName = AgentDtlResult.wCName;
                            _smsTmp.wAgentEName = AgentDtlResult.wEName;
                            _smsTmp.wType = AgentDtlResult.wType;
                            _smsTmp.wPrevStoreNegativeAmt = _oldAgent.wStoreNegative == 'N' ? 0 : _oldAgent.wStoreNegativeAmt ?? 0;
                            _smsTmp.wNewStoreNegativeAmt = _newAgent.wStoreNegative == 'N' ? 0 : _newAgent.wStoreNegativeAmt ?? 0;
                            _smsTmp.wCageCName = LoginInfo.wCageCName;
                            _smsTmp.wCageEName = LoginInfo.wCageEName;
                            _smsTmp.wCurDateTime = AgentDtlResult.wUpdDt ?? DateTime.UtcNow.AddHours(8);
                            _smsModel.pAgnetUpdateModel = _smsTmp;
                            _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                            smsModelList.Add(_smsModel);
                            BaseSetSMS(smsModelList);
                        }

                        SendSMSAgentType(_oldAgent, _newAgent);

                    }
                    //Run_CloseCommand(PopupResultType.Success);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rtn.msg);
                }
            } finally {
                IsBusy = false;
            }

        }


        private void OnEditMethodCommand(object pRecord) {
            GetAgentContactMethodLstByAgentResult _rec = pRecord as GetAgentContactMethodLstByAgentResult;
            _rec.IsShowEditBtn = false;
            _rec.IsShowSaveBtn = true;
            RaisePropertyChanged("IsShowSaveBtn");
            RaisePropertyChanged("IsShowEditBtn");
        }

        private void OnSaveMethodCommand(object pRecord) {
            GetAgentContactMethodLstByAgentResult _rec = pRecord as GetAgentContactMethodLstByAgentResult;
            GetAgentContactMethodResult _rc = new GetAgentContactMethodResult();
            string _msg = "";
            char? _action = ' ';

            // Checking
            if (_rec.wPriority <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wPriority)));
                return;
            } else if (string.IsNullOrEmpty(_rec.wType)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wContactMethod)));
                return;
            }
            if (_rec.RowID > 0) {
                _action = 'U';
                _rc.RowID = _rec.RowID;
                _rc.wAgentCodeIn = _paramIn_AgentCodeIn;
                _rc.wPriority = _rec.wPriority;
                _rc.wType = _rec.wType;
                _rc.wValue = _rec.wValue;
                _rc.wRemark = _rec.wRemark;
                _rc.wStatus = _rec.wStatus;
                //_rc.wCrtBy = _rec.wCrtBy;
                _rc.wCrtDt = _rec.wCrtDt;
                _rc.wUpdBy = (long)LoginInfo.wUserRid;
                _rc.wUpdDt = DateTime.UtcNow.AddHours(8);

            } else {
                _action = 'I';
                _rc.RowID = 0;
                _rc.wAgentCodeIn = _paramIn_AgentCodeIn;
                _rc.wPriority = _rec.wPriority;
                _rc.wType = _rec.wType;
                _rc.wValue = _rec.wValue ?? "";
                _rc.wRemark = _rec.wRemark ?? "";
                _rc.wStatus = 'A';
                _rc.wCrtBy = (long)LoginInfo.wUserRid;
                _rc.wCrtDt = DateTime.UtcNow.AddHours(8);
                _rc.wUpdBy = (long)LoginInfo.wUserRid;
                _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
            }

            try {

                SetAgentContactMethodRt _rt = new SetAgentContactMethodRt();
                GetAgentContactMethodResult[] _lst = new GetAgentContactMethodResult[1];

                _lst[0] = _rc;
                _rt.pData = _lst;
                _rt.bActionType = _action;
                SetAgentContactMethodRp _rp = __repository.SetAgentContactMethod(_rt);

                if (_rp.msg == "OK") {
                    LoadMethodLst();
                    // _rec.IsShowEditBtn = true;
                    // _rec.IsShowSaveBtn = false;
                    //  RaisePropertyChanged("IsShowSaveBtn");
                    //  RaisePropertyChanged("IsShowEditBtn");

                } else
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _msg);
            } catch {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _msg);
            }


        }

        private void OnAddMethodCommand() {
            GetAgentContactMethodLstByAgentResult _rec = new GetAgentContactMethodLstByAgentResult();
            _rec.IsShowEditBtn = false;
            _rec.IsShowSaveBtn = true;
            AgentContactMethodList.Add(_rec);
            RaisePropertyChanged("AgentContactMethodList");
        }

        private void UcNationVMCountry_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "EnteredCountry") {
                if (UcNationVM.EnteredCountry != null && AgentExtByAgentCodeIn != null && AgentDtlResult != null) {
                    if (UcNationVM.EnteredCountry.wCountryCode != "CHN") {
                        AgentExtByAgentCodeIn.wProvinceCode = "";
                        AgentExtByAgentCodeIn.wProvinceDesc = "";
                        AgentExtByAgentCodeIn.wCityCode = "";
                        AgentExtByAgentCodeIn.wCityDesc = "";
                        AgentExtByAgentCodeIn.wCountyCode = "";
                        AgentExtByAgentCodeIn.wCountyDesc = "";
                        AgentExtByAgentCodeIn.wStreetCode = "";
                        AgentExtByAgentCodeIn.wStreetDesc = "";
                    }

                    AgentDtlResult.wNationality = UcNationVM.EnteredCountry.wCountryCode ?? "";
                }
            }

        }

        public void SendSMSAgentType(GetAgent_ByKeyResult _orgAgent, GetAgent_ByKeyResult _newAgent) {
            string _contentChangeStr = "";
            _contentChangeStr += Environment.NewLine;
            bool isSendSMS = false;

            try {
                SMSAgentUpdateChangeModel _org = new SMSAgentUpdateChangeModel {
                    wAgentType = _orgAgent.wAgentType,
                    wMarketLevelType = AgentExtResult_ORG.wMarketLevelType,
                    wIsPatron = AgentExtResult_ORG.wIsPatron,
                    wNationality = _countryList.Where(q => q.wCountryCode == _orgAgent.wNationality).Any() ? _countryList.Where(q => q.wCountryCode == _orgAgent.wNationality).FirstOrDefault().wCName : "",
                    wProvince = AgentExtResult_ORG.wProvinceDesc,
                    wCity = AgentExtResult_ORG.wCityDesc,
                    wCounty = AgentExtResult_ORG.wCountyDesc,
                    wNickName = _orgAgent.wNickName ?? "",
                    wMDBossPhoto = "",
                    wEmail = _orgAgent.wEmail,
                    wQQ = _orgAgent.wQQ,
                    wWeChat = _orgAgent.wWeChat,
                    wWhatsApp = _orgAgent.wWhatsapp,
                    wLINE = _orgAgent.wLine
                };


                SMSAgentUpdateChangeModel _new = new SMSAgentUpdateChangeModel {
                    wAgentType = _newAgent.wAgentType,
                    wMarketLevelType = AgentExtResult_ORG.wMarketLevelType, // not editable
                    wIsPatron = AgentExtResult_ORG.wIsPatron, // not editable
                    wNationality = _countryList.Where(q => q.wCountryCode == _newAgent.wNationality).Any() ? _countryList.Where(q => q.wCountryCode == _newAgent.wNationality).FirstOrDefault().wCName : "",
                    wProvince = _newAgent.wProvinceDesc ?? "",
                    wCity = _newAgent.wCityDesc ?? "",
                    wCounty = _newAgent.wCountyDesc ?? "",
                    wNickName = _newAgent.wNickName ?? "",
                    wMDBossPhoto = "",
                    wEmail = _newAgent.wEmail,
                    wQQ = _newAgent.wQQ,
                    wWeChat = _newAgent.wWeChat,
                    wWhatsApp = _newAgent.wWhatsapp,
                    wLINE = _newAgent.wLine
                };

                _contentChangeStr += GetSMSAgentUpdateContentStr(_org, _new, ref isSendSMS);

                if (isSendSMS) {
                    List<SetSMSModel> smsModelList = new List<SetSMSModel>();

                    SetSMSModel _smsModel = new SetSMSModel();
                    _smsModel.wAgentCodeIn = AgentDtlResult.wAgentCodeIn;
                    _smsModel.SMSType = SMSTemplateType.SMS_AGENTTYPE;
                    _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                    _smsModel.ActionType = 'I';
                    _smsModel.RowID = AgentDtlResult.RowID;

                    SMSAgentUpdateModel _smsTmp = new SMSAgentUpdateModel();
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
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }

        }

        #endregion

    }
}
