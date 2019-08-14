using RollsMary.Base.View;


namespace RollsMary.Poker.View {
    /// <summary>
    /// Interaction logic for DevicesLstView.xaml
    /// </summary>
    public partial class PokerAgentRollManagementView : BaseCore {
        public PokerAgentRollManagementView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerAgentRollManagementView(null);
            InitializeComponent();
        }

        public PokerAgentRollManagementView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerAgentRollManagementView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PokerAgentRollManagementView(null);
        }
    }
}
