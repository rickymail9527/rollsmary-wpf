using RollsMary.Base.View;

namespace RollsMary.Poker.View.Popup {
    /// <summary>
    /// Description for PokerRatioView.
    /// </summary>
    public partial class PokerRatioView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the BPlayRatioView class.
        /// </summary>
        public PokerRatioView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerRatioViewModel(null);
            InitializeComponent();
        }
        public PokerRatioView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerRatioViewModel(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PokerRatioViewModel(null);
        }
    }
}
