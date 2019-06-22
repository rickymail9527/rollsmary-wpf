using RollsMary.Base.View;


namespace RollsMary.Agent.View {
    /// <summary>
    /// 戶口資料 > 戶口備註管理 dtl
    /// Interaction logic for AgentRemarkHisDtl.xaml
    /// </summary>
    public partial class AgentRemarkHisDtlView : BaseCore {
        public AgentRemarkHisDtlView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentRemarkHisDtl(null);
            InitializeComponent();
        }

        public AgentRemarkHisDtlView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentRemarkHisDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentRemarkHisDtl(null);
        }
    }
}
