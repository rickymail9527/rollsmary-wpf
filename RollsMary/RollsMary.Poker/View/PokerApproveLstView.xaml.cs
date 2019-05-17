using RollsMary.Base.View;


namespace RollsMary.Poker.View {
    /// <summary>
    /// Interaction logic for DevicesLstView.xaml
    /// </summary>
    public partial class PokerApproveLstView : BaseCore {
        public PokerApproveLstView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerApproveLstView(null);
            InitializeComponent();
        }

        public PokerApproveLstView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerApproveLstView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PokerApproveLstView(null);
        }
    }
}
