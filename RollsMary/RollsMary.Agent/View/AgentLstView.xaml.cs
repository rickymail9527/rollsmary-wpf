using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// 戶口資料 > 戶口列表
    /// Interaction logic for AgentLst.xaml
    /// </summary>
    public partial class AgentLstView : BaseCore {
        public AgentLstView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentLst(null);
            InitializeComponent();
        }

        public AgentLstView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentLst(null);
        }
    }
}
