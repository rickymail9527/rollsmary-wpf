using RollsMary.Base.View;


namespace RollsMary.Poker.View.Popup {
    /// <summary>
    /// Interaction logic for PopupOperateTableHisView.xaml
    /// </summary>
    public partial class PopupPokerAddCustView : BaseCore {
        public PopupPokerAddCustView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PopupPokerAddCust(null);
            InitializeComponent();
        }

        public PopupPokerAddCustView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PopupPokerAddCust(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupPokerAddCust(null);
        }
    }
}
