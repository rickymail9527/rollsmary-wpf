using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel {
    public class AgentExpCreditLstViewModel : ViewModelBase {
        public override void Cleanup() {
            if (_spvm != null) {
                _spvm.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentExpCreditLstViewModel>(TypeKey);
        }

        #region properties
        private IAgentRepository __repository;

        #endregion

        public AgentExpCreditLstViewModel(IAgentRepository pRepository) {
            __repository = pRepository;
        }

        #region ICommand
        private ICommand _ChkStopExpCommand;
        public ICommand ChkStopExpCommand {
            get {
                if (_ChkStopExpCommand == null) {
                    _ChkStopExpCommand = new RelayCommand<GetAgentExpCreditResult>((param) => ChkStopExpRecord(param));
                }
                return _ChkStopExpCommand;
            }
        }
        #endregion

        #region Getter and Setter
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<SearchPanelModel>();
                    //上線戶口
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.AgentCode,
                        pVisibility = true,
                        pSeq = 1,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //上線戶口
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.AgentCode2,
                        pVisibility = true,
                        pSeq = 2,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                }
                _spvm.UcAgentCodeVM.wAgentCodeText = Lang.global_txtUpperAgent;
                return _spvm;
            }
        }

        private DataList<GetAgentExpCreditResult> _AgentExpCreditLst;
        public DataList<GetAgentExpCreditResult> AgentExpCreditLst { get { return _AgentExpCreditLst; } set { Set(() => AgentExpCreditLst, ref _AgentExpCreditLst, value); } }

        #endregion

        #region ICommand

        #endregion

        #region public functions
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.AGENTEXPCREDIT_LST;
            TitleName = "AgentExpCreditLst";
            this.TitleName = Lang.txtExpCreditLst;
            base.Set_ViewModel();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            LoadData();
            base.Run_SearchCommand();
        }

        public override bool Before_SaveCommand() {
            if (AgentExpCreditLst.GetChange().Count == 0) {
                //ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        #endregion

        #region private functions
        private async void LoadData() {
            IsBusy = true;
            GetAgentExpCreditRt _rt = new GetAgentExpCreditRt() {
                pUpLvlAgentCodeIn = (_spvm.UcAgentCodeVM.AgentData != null) ? _spvm.UcAgentCodeVM.wAgentCodeIn : "",
                pAgentCodeIn = (_spvm.UcAgentCodeVM2.AgentData != null) ? _spvm.UcAgentCodeVM2.wAgentCodeIn : "",
                pLineGrp = LoginInfo.wLineGrp
            };
            GetAgentExpCreditRp _u = await __repository.GetAgentExpCredit(_rt);
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    AgentExpCreditLst = new DataList<GetAgentExpCreditResult>(_u.wLst);
                } else {
                    if (AgentExpCreditLst != null) {
                        AgentExpCreditLst.Clear();
                    }

                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }

            IsBusy = false;
        }

        private async void SaveData() {
            List<GetAgentExpCreditResult> _tempResult = new List<GetAgentExpCreditResult>();
            if (AgentExpCreditLst != null)
                _tempResult.AddRange(AgentExpCreditLst.GetChange().ToList());

            if (_tempResult.Count > 0) {
                foreach (var item in _tempResult) {
                    item.wUpdBy = base.UpdateUserRid ?? 0;
                }
                SetAgentExpCreditRt _rt = new SetAgentExpCreditRt() { pData = _tempResult.ToArray(), pUpdBy = base.UpdateUserRid ?? 0, bActionType = 'U' };
                string _msg = await __repository.SetAgentExpCredit(_rt);
                if (_msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _msg);
                }
            }
        }

        private void ChkStopExpRecord(GetAgentExpCreditResult pdata) {
            if (pdata != null) {
                if (pdata.wStopExp == 'Y') {
                    pdata.wExpCreditAmt = 0;
                    RaisePropertyChanged("wExpCreditAmt");
                }
            }

        }
        #endregion

    }
}
