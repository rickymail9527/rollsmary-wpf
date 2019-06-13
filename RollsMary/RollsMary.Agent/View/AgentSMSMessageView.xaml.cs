using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// 戶口資料 > 戶口列表 > 戶口管理
    /// Interaction logic for AgentDtl.xaml
    /// </summary>
    public partial class AgentSMSMessageView : BaseCore {
        public AgentSMSMessageView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentSMSMessage(null);
            InitializeComponent();
        }

        public AgentSMSMessageView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentSMSMessage(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentSMSMessage(null);
        }
    }
}
