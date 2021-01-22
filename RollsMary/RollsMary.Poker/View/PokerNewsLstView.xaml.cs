using RollsMary.Base.View;


namespace RollsMary.Poker.View {
    /// <summary>
    /// Interaction logic for DevicesLstView.xaml
    /// </summary>
    public partial class PokerNewsLstView : BaseCore {
        public PokerNewsLstView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerNewsLst(null);
            InitializeComponent();
        }

        public PokerNewsLstView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerNewsLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PokerNewsLst(null);
        }
    }
}
