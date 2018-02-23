using GalaSoft.MvvmLight.CommandWpf;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel {
    public class AgentExtMembershipViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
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
        #endregion

        #region ICommand

        #endregion

        #region Getter and Setter

        private GetAgentExtByAgentCodeInResult _AgentExtByAgentCodeIn;
        public GetAgentExtByAgentCodeInResult AgentExtByAgentCodeIn { get { return _AgentExtByAgentCodeIn; } set { Set(() => AgentExtByAgentCodeIn, ref _AgentExtByAgentCodeIn, value); } }

        private GetAgentExtByAgentCodeInResult _tmpAgentExtByAgentCodeIn;
        public GetAgentExtByAgentCodeInResult tmpAgentExtByAgentCodeIn { get { return _tmpAgentExtByAgentCodeIn; } set { Set(() => tmpAgentExtByAgentCodeIn, ref _tmpAgentExtByAgentCodeIn, value); } }

        private GetAgent_ByKeyResult __Agent_ByKeyData = new GetAgent_ByKeyResult();
        public GetAgent_ByKeyResult Agent_ByKeyData {
            get {
                if (__Agent_ByKeyData == null)
                    __Agent_ByKeyData = new GetAgent_ByKeyResult();

                return __Agent_ByKeyData;
            }
            private set {
                Set(() => Agent_ByKeyData, ref __Agent_ByKeyData, value);
            }
        }

        private DataList<GetAgentContactMethodLstByAgentResult> _AgentContactMethodList = new DataList<GetAgentContactMethodLstByAgentResult>();
        public DataList<GetAgentContactMethodLstByAgentResult> AgentContactMethodList { get { return _AgentContactMethodList; } set { Set(() => AgentContactMethodList, ref _AgentContactMethodList, value); } }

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
            if (ParamIn.bData is GetAgent_ByKeyResult) {

                //Data Binding
                Agent_ByKeyData = (GetAgent_ByKeyResult)ParamIn.bData;

                //Load mAgentExt
                GetAgentExtByAgentCodeInRt _rt = new GetAgentExtByAgentCodeInRt() {
                    pAgentCodeIn = Agent_ByKeyData.wAgentCodeIn
                };
                GetAgentExtByAgentCodeInRp _u = __repository.GetAgentExtByAgentCodeIn(_rt);
                if (_u.msg == "OK") {
                    UcAgentCodeVM.IsPopup = false;
                    UcAgentCodeVM.Vis_AgentRemark = false;
                    UcAgentCodeVM.wAgentCodeIn = ParamIn.bAgentCodeIn;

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
                LoadMethodLst();
            }

            base.Preload();
        }

        public void LoadMethodLst() {
            GetAgentContactMethodLstByAgentRt _rt = new GetAgentContactMethodLstByAgentRt() {
                pAgentCodeIn = Agent_ByKeyData.wAgentCodeIn,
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

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        #endregion

        #region private functions
        private async void SaveData() {
            string _msg = "";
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

                if (_msg == "OK")
                    base.Run_CloseCommand(PopupResultType.Success);
                else
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _msg);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _msg);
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
                _rc.wAgentCodeIn = Agent_ByKeyData.wAgentCodeIn;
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
                _rc.wAgentCodeIn = Agent_ByKeyData.wAgentCodeIn;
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
        #endregion

    }
}
