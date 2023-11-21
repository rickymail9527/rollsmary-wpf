using RollsMary.Agent.AgentService;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Agent.ViewModel {
    public class AgentManagerViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentManagerViewModel>(TypeKey);
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTMANAGER;
            ModuleTitle = Lang.txtAgentManager;
            TitleName = Lang.txtAgentManager;
            base.Set_ViewModel();
        }

        public override void Preload() {
            base.Preload();
            Agent = ParamIn.bData as GetAgent_ByKeyResult;
        }

        private GetAgent_ByKeyResult _agent;
        public GetAgent_ByKeyResult Agent {
            get { return _agent; }
            set { Set(() => Agent, ref _agent, value); }
        }

        public override void Run_SaveCommand() {
            base.Run_SaveCommand();
            if (IsPopup) {
                this.PopupClose(true);
            }
        }
    }
}
