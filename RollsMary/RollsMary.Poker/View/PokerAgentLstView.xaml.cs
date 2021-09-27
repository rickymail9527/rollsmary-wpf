using RollsMary.Base.View;


namespace RollsMary.Poker.View {
    /// <summary>
    /// Interaction logic for PokerLstV2View.xaml
    /// </summary>
    public partial class PokerAgentLstView : BaseCore {
        public PokerAgentLstView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerAgentLst(null);
            InitializeComponent();
        }

        public PokerAgentLstView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerAgentLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PokerAgentLst(null);
        }
    }
}
