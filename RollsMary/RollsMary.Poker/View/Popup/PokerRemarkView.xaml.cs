using RollsMary.Base.View;

namespace RollsMary.Poker.View {
    /// <summary>
    /// Description for PlaceRemarkView.
    /// </summary>
    public partial class PokerRemarkView : BaseCore {

        public PokerRemarkView() {
            this.DataContext = ViewModel.ViewModelLocator.PlaceRemarkViewModel(null);
            InitializeComponent();
        }

        public PokerRemarkView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PlaceRemarkViewModel(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PlaceRemarkViewModel(null);
        }
    }
}
