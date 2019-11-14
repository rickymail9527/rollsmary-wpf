using RollsMary.Base.View;


namespace RollsMary.Poker.View.Popup {
    /// <summary>
    /// Interaction logic for DevicesLstView.xaml
    /// </summary>
    public partial class PopupPokerEventDtlView : BaseCore {
        public PopupPokerEventDtlView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PopupPokerEventDtl(null);
            InitializeComponent();
        }

        public PopupPokerEventDtlView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PopupPokerEventDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupPokerEventDtl(null);
        }

        private void ListViewEx_SelectionChanged(object sender, System.Windows.Controls.SelectionChangedEventArgs e) {

        }
    }
}
