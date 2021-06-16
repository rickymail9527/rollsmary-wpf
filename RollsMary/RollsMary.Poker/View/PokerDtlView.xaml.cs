using RollsMary.Base.View;


namespace RollsMary.Poker.View {
    /// <summary>
    /// Interaction logic for DevicesLstView.xaml
    /// </summary>
    public partial class PokerDtlView : BaseCore {
        public PokerDtlView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerDtlView(null);
            InitializeComponent();
        }

        public PokerDtlView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerDtlView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PokerDtlView(null);
        }

        private void ListViewEx_SelectionChanged(object sender, System.Windows.Controls.SelectionChangedEventArgs e) {

        }
    }
}
