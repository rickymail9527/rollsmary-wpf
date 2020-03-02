using RollsMary.Base.View;


namespace RollsMary.Poker.View {
    /// <summary>
    /// Interaction logic for DevicesLstView.xaml
    /// </summary>
    public partial class PokerQueueDtlView : BaseCore {
        public PokerQueueDtlView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerQueueDtlViewModel(null);
            InitializeComponent();
        }

        public PokerQueueDtlView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerQueueDtlViewModel(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PokerQueueDtlViewModel(null);
        }

        private void ListViewEx_SelectionChanged(object sender, System.Windows.Controls.SelectionChangedEventArgs e) {

        }
    }
}
