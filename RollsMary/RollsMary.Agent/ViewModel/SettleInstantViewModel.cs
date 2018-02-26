using RollsMary.Agent.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Agent.ViewModel {
    public class SettleInstantViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SettleInstantViewModel>(TypeKey);
        }

        private AgentRepository _repository = new AgentRepository();
        public SettleInstantViewModel() {

        }

        public override void Set_ViewModel() {
            base.Set_ViewModel();
            FunctionCd = ViewModelCode.NEWAGENTCODELST;
            ModuleTitle = "SettleInstant";
            TitleName = Lang.btnSettleTranInstant;
        }
    }
}
