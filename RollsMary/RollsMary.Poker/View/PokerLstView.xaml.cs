using RollsMary.Base.View;


namespace RollsMary.Poker.View {
    /// <summary>
    /// Interaction logic for DevicesLstView.xaml
    /// </summary>
    public partial class PokerLstView : BaseCore {
        public PokerLstView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerLstView(null);
            InitializeComponent();
        }

        public PokerLstView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerLstView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PokerLstView(null);
        }
    }
}
