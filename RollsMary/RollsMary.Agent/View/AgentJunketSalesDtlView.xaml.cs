using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for AgentJunketSalesDtl.xaml
    /// </summary>
    public partial class AgentJunketSalesDtlView : BaseCore {
        public AgentJunketSalesDtlView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentJunketSalesDtl(null);
            InitializeComponent();
        }

        public AgentJunketSalesDtlView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentJunketSalesDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentJunketSalesDtl(null);
        }
    }
}
