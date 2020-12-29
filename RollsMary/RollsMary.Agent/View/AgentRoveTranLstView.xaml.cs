using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for AgentRoveTranLstView.xaml
    /// </summary>
    public partial class AgentRoveTranLstView :  BaseCore  {
        public AgentRoveTranLstView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentRoveTranLst(null);
            InitializeComponent();
        }

        public AgentRoveTranLstView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentRoveTranLst(pKey);                      
            InitializeComponent();
        }
    }
}
