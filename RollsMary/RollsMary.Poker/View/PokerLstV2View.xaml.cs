using RollsMary.Base.View;


namespace RollsMary.Poker.View {
    /// <summary>
    /// Interaction logic for PokerLstV2View.xaml
    /// </summary>
    public partial class PokerLstV2View : BaseCore {
        public PokerLstV2View() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerLstV2(null);
            InitializeComponent();
        }

        public PokerLstV2View(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerLstV2(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PokerLstV2(null);
        }
    }
}
