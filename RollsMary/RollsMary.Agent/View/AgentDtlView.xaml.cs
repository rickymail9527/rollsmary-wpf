using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// 戶口資料 > 戶口列表 > 戶口管理
    /// Interaction logic for AgentDtl.xaml
    /// </summary>
    public partial class AgentDtlView : BaseCore {
        public AgentDtlView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentDtl(null);
            InitializeComponent();
        }

        public AgentDtlView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentDtl(null);
        }
    }
}
