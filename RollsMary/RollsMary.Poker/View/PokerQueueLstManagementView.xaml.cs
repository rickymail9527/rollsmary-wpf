using RollsMary.Base.View;


namespace RollsMary.Poker.View {
    /// <summary>
    /// Interaction logic for DevicesLstView.xaml
    /// </summary>
    public partial class PokerQueueLstManagementView : BaseCore {
        public PokerQueueLstManagementView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerQueueLstManagementViewModel(null);
            InitializeComponent();
        }

        public PokerQueueLstManagementView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerQueueLstManagementViewModel(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PokerQueueLstManagementViewModel(null);
        }
    }
}
