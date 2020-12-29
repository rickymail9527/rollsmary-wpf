using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for AgentRoveLstView.xaml
    /// </summary>
    public partial class AgentRoveLstView : BaseCore {
        public AgentRoveLstView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentRoveLst(null);
            InitializeComponent();
        }

        public AgentRoveLstView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentRoveLst(pKey);                      
            InitializeComponent();
        }
    }
}
