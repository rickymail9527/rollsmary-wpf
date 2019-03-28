using RollsMary.Base.View;


namespace RollsMary.Poker.View.Popup {
    /// <summary>
    /// Interaction logic for PopupOperateTableHisView.xaml
    /// </summary>
    public partial class PopupPokerPlayerDtlView : BaseCore {
        public PopupPokerPlayerDtlView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PopupPokerAgentAddCapitalView(null);
            InitializeComponent();
        }

        public PopupPokerPlayerDtlView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PopupPokerAgentAddCapitalView(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupPokerAgentAddCapitalView(null);
        }
    }
}
