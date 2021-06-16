using RollsMary.Base.View;

namespace RollsMary.Poker.View {
    /// <summary>
    /// Description for CCAgentIOUOsView.
    /// </summary>
    public partial class PopupPokerSendSMSView : BaseCore {

        public PopupPokerSendSMSView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PopupPokerSendSMSViewModel(null);
            InitializeComponent();
        }

        public PopupPokerSendSMSView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PopupPokerSendSMSViewModel(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Poker.ViewModel.ViewModelLocator.PopupPokerSendSMSViewModel(null);
        }
    }
}
