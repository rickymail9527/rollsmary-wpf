using RollsMary.Base.View;


namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for AgentRoveDtlView.xaml
    /// </summary>
    public partial class AgentRoveDtlView : BaseCore {
        public AgentRoveDtlView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentRoveDtl(null);
            InitializeComponent();
        }

        public AgentRoveDtlView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentRoveDtl(pKey);                      
            InitializeComponent();
        }
    }
}
