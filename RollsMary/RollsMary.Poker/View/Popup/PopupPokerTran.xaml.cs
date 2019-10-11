using RollsMary.Base.View;

namespace RollsMary.Poker.View {
    /// <summary>
    /// Description for CCAgentIOUOsView.
    /// </summary>
    public partial class PopupPokerTranView : BaseCore {

        public PopupPokerTranView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PopupPokerTran(null);
            InitializeComponent();
        }

        public PopupPokerTranView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PopupPokerTran(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Poker.ViewModel.ViewModelLocator.PopupPokerTran(null);
        }
    }
}
