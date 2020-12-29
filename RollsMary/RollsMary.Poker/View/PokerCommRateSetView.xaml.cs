using RollsMary.Base.View;


namespace RollsMary.Poker.View {
    /// <summary>
    /// Interaction logic for DevicesLstView.xaml
    /// </summary>
    public partial class PokerCommRateSetView : BaseCore {
        public PokerCommRateSetView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerCommRateSetViewModel(null);
            InitializeComponent();
        }

        public PokerCommRateSetView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerCommRateSetViewModel(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PokerCommRateSetViewModel(null);
        }
    }
}
