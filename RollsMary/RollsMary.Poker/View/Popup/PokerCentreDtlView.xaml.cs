using RollsMary.Base.View;

namespace RollsMary.Poker.View.Popup {
    /// <summary>
    /// Interaction logic for PokerCentreDtlView.xaml
    /// </summary>
    public partial class PokerCentreDtlView : BaseCore {
        public PokerCentreDtlView() {
            this.DataContext = ViewModel.ViewModelLocator.PokerCentreDtlViewModel(null);
            InitializeComponent();
        }

        public PokerCentreDtlView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PokerCentreDtlViewModel(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PokerCentreDtlViewModel(null);
        }
    }
}
