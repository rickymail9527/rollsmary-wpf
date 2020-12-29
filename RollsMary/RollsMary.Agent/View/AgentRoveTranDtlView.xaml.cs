using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for AgentRoveTranDtlView.xaml
    /// </summary>
    public partial class AgentRoveTranDtlView : BaseCore {
        public AgentRoveTranDtlView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentRoveTranDtl(null);
            InitializeComponent();
        }

        public AgentRoveTranDtlView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentRoveTranDtl(pKey);                      
            InitializeComponent();
        }
    }
}
