using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// 戶口資料 > 戶口列表 > 戶口管理
    /// Interaction logic for AgentDtl.xaml
    /// </summary>
    public partial class AgentDtlMDBossView : BaseCore {
        public AgentDtlMDBossView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentDtl(null);
            InitializeComponent();
        }

        public AgentDtlMDBossView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentDtl(null);
        }
    }
}
