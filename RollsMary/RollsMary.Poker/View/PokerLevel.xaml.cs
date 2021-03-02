using RollsMary.Base.View;


namespace RollsMary.Poker.View {
    /// <summary>
    /// Interaction logic for PokerLstV2View.xaml
    /// </summary>
    public partial class PokerLevelView : BaseCore {
        public PokerLevelView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerLevel(null);
            InitializeComponent();
        }

        public PokerLevelView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerLevel(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PokerLevel(null);
        }
    }
}
