using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;

namespace RollsMary.Agent.ViewModel {
    public class AgentJunketDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            if (UcCompanyVM != null) {
                UcCompanyVM.Cleanup();
            }
            if (UcAgentCdVM != null) {
                UcAgentCdVM.Cleanup();
            }
            if (UcAmountVM_Credit != null) {
                UcAmountVM_Credit.Cleanup();
            }
            if (UcAmountVM_Capital != null) {
                UcAmountVM_Capital.Cleanup();
            }
            if (UcAmountVM_Mth != null) {
                UcAmountVM_Mth.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentJunketDtlViewModel>(TypeKey);
        }

        private AgentRepository _repository = new AgentRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTJUNKETDTL;
            ModuleTitle = Lang.global_txtAgentJunket;
            SetDtlTitleName(Lang.global_txtAgentJunket);
            base.Set_ViewModel();
        }

        public override void Preload() {
            IsNew = PageActionType == ActionType.INSERT;
            LoadJunketLst();
            LoadData();

        }

        private bool _IsNew;
        public bool IsNew {
            get { return _IsNew; }
            set { Set(() => IsNew, ref _IsNew, value); }
        }

        private ObservableCollection<GetJunketLstResult> __JunketLst;
        public ObservableCollection<GetJunketLstResult> JunketLst { get { return __JunketLst; } set { Set(() => JunketLst, ref __JunketLst, value); } }

        private GetAgentJunket_ByRowIDResult _AgentJunketResult;
        public GetAgentJunket_ByRowIDResult AgentJunketResult {
            get { return _AgentJunketResult; }
            set { Set(() => AgentJunketResult, ref _AgentJunketResult, value); }
        }

        private UcCompanyViewModel _UcCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel();
                    _UcCompanyVM.IsShowAllLocation = UcCompanyVM.IsShowComp = _UcCompanyVM.IsShowCurrCode = _UcCompanyVM.IsShowAllCompany = _UcCompanyVM.IsShowLocation = false;
                    _UcCompanyVM.IsShowDropDownComp = true;
                    _UcCompanyVM.wCurrCode = LoginInfo.wCurrCode;
                }
                return _UcCompanyVM;
            }
        }

        private UcAgentViewModel _UcAgentCdVM;
        public UcAgentViewModel UcAgentCdVM {
            get {
                if (_UcAgentCdVM == null) {
                    _UcAgentCdVM = new UcAgentViewModel(this.FunctionCd) { wIsEnabled = false };
                    _UcAgentCdVM.wAgentCodeText = Lang.wAgent;
                }
                return _UcAgentCdVM;
            }

        }

        private UcAmountViewModel _UcAmountVM_Credit;
        public UcAmountViewModel UcAmountVM_Credit {
            get {
                if (_UcAmountVM_Credit == null) {
                    _UcAmountVM_Credit = new UcAmountViewModel() {
                        wTxtAmount = Lang.wCreditAmt,
                        VisCurrCode = System.Windows.Visibility.Collapsed
                    };
                }
                return _UcAmountVM_Credit;
            }
        }

        private UcAmountViewModel _UcAmountVM_Capital;
        public UcAmountViewModel UcAmountVM_Capital {
            get {
                if (_UcAmountVM_Capital == null) {
                    _UcAmountVM_Capital = new UcAmountViewModel() {
                        wTxtAmount = Lang.wCapitalAmt,
                        VisCurrCode = System.Windows.Visibility.Collapsed
                    };
                }
                return _UcAmountVM_Capital;
            }
        }

        private UcAmountViewModel _UcAmountVM_Mth;
        public UcAmountViewModel UcAmountVM_Mth {
            get {
                if (_UcAmountVM_Mth == null) {
                    _UcAmountVM_Mth = new UcAmountViewModel() {
                        wTxtAmount = Lang.wMthInterestAmt,
                        VisCurrCode = System.Windows.Visibility.Collapsed
                    };
                }
                return _UcAmountVM_Mth;
            }
        }

        public override bool Before_SaveCommand() {
            var _result = DoValidation(new Dictionary<string, bool>() {
                { Lang.wCapitalAmt + Lang.global_msgErrCannotBeZero, UcAmountVM_Capital.wAmount == 0 },
                { Lang.wCreditAmt + Lang.global_msgErrCannotBeZero, UcAmountVM_Credit.wAmount == 0 },
                { Lang.wMthInterestAmt +  Lang.global_msgErrCannotBeZero, UcAmountVM_Mth.wAmount == 0 },
                { Lang.msgInfoPlsInput + Lang.wJunket, AgentJunketResult.wJunketID <= 0 }
            });

            AgentJunketResult.wCompNo = UcCompanyVM.wCompNo;
            AgentJunketResult.wAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
            AgentJunketResult.wCapital = UcAmountVM_Capital.wAmount;
            AgentJunketResult.wCredit = UcAmountVM_Credit.wAmount;
            AgentJunketResult.wMthInterest = UcAmountVM_Mth.wAmount;

            return _result && base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData(false);
        }

        public override void Run_DelCommand() {
            SaveData(true);
        }

        private async void LoadJunketLst() {
            var _rp = await _repository.GetJunketLst();
            if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                JunketLst = new ObservableCollection<GetJunketLstResult>(_rp.wLst);
            }
        }

        private async void LoadData() {
            UcCompanyVM.wCompNo = LoginInfo.wCompNo;
            if (ParamIn.bRowID > 0) {
                var _rp = await _repository.GetAgentJunket_ByRowID(ParamIn.bRowID);
                if (_rp.msg == "OK") {
                    AgentJunketResult = _rp.wResult;
                } else {
                    ShowMessage(DialogType.Error, Lang.txtMsgNoRecord);
                }
            } else {
                AgentJunketResult = new GetAgentJunket_ByRowIDResult {
                    wCompNo = LoginInfo.wCompNo,
                    wAgentCodeIn = ParamIn.bAgentCodeIn,
                    wJoinDate = DateTime.Now,
                    wTerminateDate = DateTime.Now,
                    wCapital = 0,
                    wCredit = 0,
                    wMthInterest = 0,
                    wStatus = 'A',
                    wJunketID = 0,
                    wUpdDt = DateTime.Now
                };
            }

            UcCompanyVM.wCompNo = AgentJunketResult.wCompNo;
            UcAgentCdVM.wAgentCodeIn = AgentJunketResult.wAgentCodeIn;
            UcAmountVM_Capital.wAmount = AgentJunketResult.wCapital;
            UcAmountVM_Credit.wAmount = AgentJunketResult.wCredit;
            UcAmountVM_Mth.wAmount = AgentJunketResult.wMthInterest;

        }

        private async void SaveData(bool isDelete) {
            if (AgentJunketResult != null) {
                AgentJunketResult.wUpdBy = base.UpdateUserRid ?? 0;
            }
            var _rt = new SetAgentJunketRt() {
                pData = new GetAgentJunket_ByRowIDResult[] { AgentJunketResult },
                bMainCompNo = LoginInfo.wCompMainNo,
                bActionType = isDelete ? 'D' : (IsNew ? 'I' : 'U')
            };
            var _rp = await _repository.SetAgentJunket(_rt);
            if (_rp.msg == "OK") {
                ShowMessage(DialogType.Information, isDelete ? Lang.global_msgDelSuccess : Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, _rp.msg);
            }
        }
    }
}
