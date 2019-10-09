using RollsMary.Base.View;

namespace RollsMary.Poker.View.Popup {
    /// <summary>
    /// Description for PokerRatioView.
    /// </summary>
    public partial class PokerAmtTypeView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the BPlayRatioView class.
        /// </summary>
        public PokerAmtTypeView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerAmtTypeViewModel(null);
            InitializeComponent();
        }
        public PokerAmtTypeView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerAmtTypeViewModel(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PokerAmtTypeViewModel(null);
        }
    }
}
