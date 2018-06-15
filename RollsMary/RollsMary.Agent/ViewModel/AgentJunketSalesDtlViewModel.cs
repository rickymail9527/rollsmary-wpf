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
    public class AgentJunketSalesDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            if (UcCompanyVM != null) {
                UcCompanyVM.Cleanup();
            }
            if (UcAgentCdVM != null) {
                UcAgentCdVM.Cleanup();
            }
            if (UcDateVM != null) {
                UcDateVM.Cleanup();
            }
            if (UcAmountVM_Rolling != null) {
                UcAmountVM_Rolling.Cleanup();
            }
            if (UcAmountVM_WinLoss != null) {
                UcAmountVM_WinLoss.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentJunketSalesDtlViewModel>(TypeKey);
        }

        private AgentRepository _repository = new AgentRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTJUNKETSALESDTL;
            ModuleTitle = Lang.global_txtAgentJunketSales;
            SetDtlTitleName(Lang.global_txtAgentJunketSales);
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

        private GetAgentJunketSales_ByRowIDResult _AgentJunketSalesResult;
        public GetAgentJunketSales_ByRowIDResult AgentJunketSalesResult {
            get { return _AgentJunketSalesResult; }
            set { Set(() => AgentJunketSalesResult, ref _AgentJunketSalesResult, value); }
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

        private UcDateViewModel _UcDateVM;
        public UcDateViewModel UcDateVM {
            get {
                //Load when using control
                if (_UcDateVM == null) {
                    _UcDateVM = new UcDateViewModel();
                    _UcDateVM.IsShowYearMth = true;
                }
                return _UcDateVM;
            }
        }

        private UcAmountViewModel _UcAmountVM_Rolling;
        public UcAmountViewModel UcAmountVM_Rolling {
            get {
                if (_UcAmountVM_Rolling == null) {
                    _UcAmountVM_Rolling = new UcAmountViewModel() {
                        wTxtAmount = Lang.wRollingAmt,
                        VisCurrCode = System.Windows.Visibility.Collapsed
                    };
                }
                return _UcAmountVM_Rolling;
            }
        }

        private UcAmountViewModel _UcAmountVM_WinLoss;
        public UcAmountViewModel UcAmountVM_WinLoss {
            get {
                if (_UcAmountVM_WinLoss == null) {
                    _UcAmountVM_WinLoss = new UcAmountViewModel() {
                        wTxtAmount = Lang.wWinLossAmt,
                        VisCurrCode = System.Windows.Visibility.Collapsed
                    };
                }
                return _UcAmountVM_WinLoss;
            }
        }

        public override bool Before_SaveCommand() {
            var _result = DoValidation(new Dictionary<string, bool>() {
                { Lang.wRollingAmt + Lang.global_msgErrCannotBeZero, UcAmountVM_Rolling.wAmount == 0 },
                { Lang.wWinLossAmt + Lang.global_msgErrCannotBeZero, UcAmountVM_WinLoss.wAmount == 0 },
                { Lang.msgInfoPlsInput + Lang.wJunket, AgentJunketSalesResult.wJunketID <= 0 },
                { Lang.msgInfoPlsInput + Lang.wYearMth, String.IsNullOrEmpty(AgentJunketSalesResult.wYearMth) }
            });

            AgentJunketSalesResult.wCompNo = UcCompanyVM.wCompNo;
            AgentJunketSalesResult.wAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
            AgentJunketSalesResult.wRolling = UcAmountVM_Rolling.wAmount;
            AgentJunketSalesResult.wWinLoss = UcAmountVM_WinLoss.wAmount;
            AgentJunketSalesResult.wYearMth = UcDateVM.wYearMth;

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
            if (ParamIn.bRowID > 0) {
                var _rp = await _repository.GetAgentJunketSales_ByRowID(ParamIn.bRowID);
                if (_rp.msg == "OK") {
                    AgentJunketSalesResult = _rp.wResult;
                } else {
                    ShowMessage(DialogType.Error, Lang.txtMsgNoRecord);
                }
            } else {
                AgentJunketSalesResult = new GetAgentJunketSales_ByRowIDResult {
                    wCompNo = LoginInfo.wCompNo,
                    wAgentCodeIn = ParamIn.bAgentCodeIn,
                    wRolling = 0,
                    wWinLoss = 0,
                    wYearMth = LoginInfo.wYearMth,
                    wUpdDt = DateTime.Now,
                    wJunketID = 0
                };
            }

            UcCompanyVM.wCompNo = AgentJunketSalesResult.wCompNo;
            UcAgentCdVM.wAgentCodeIn = AgentJunketSalesResult.wAgentCodeIn;
            UcAmountVM_Rolling.wAmount = AgentJunketSalesResult.wRolling;
            UcAmountVM_WinLoss.wAmount = AgentJunketSalesResult.wWinLoss;
            UcDateVM.wYearMth = AgentJunketSalesResult.wYearMth;

        }

        private async void SaveData(bool isDelete) {
            if (AgentJunketSalesResult != null) {
                AgentJunketSalesResult.wUpdBy = base.UpdateUserRid ?? 0;
            }

            var _rt = new SetAgentJunketSalesRt() {
                pData = new GetAgentJunketSales_ByRowIDResult[] { AgentJunketSalesResult },
                bMainCompNo = LoginInfo.wCompMainNo,
                bActionType = isDelete ? 'D' : (IsNew ? 'I' : 'U')
            };

            var _rp = await _repository.SetAgentJunketSales(_rt);
            if (_rp.msg == "OK") {
                ShowMessage(DialogType.Information, isDelete ? Lang.global_msgDelSuccess : Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, _rp.msg);
            }
        }
    }
}
