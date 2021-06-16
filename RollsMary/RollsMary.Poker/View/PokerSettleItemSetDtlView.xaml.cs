using RollsMary.Base.View;

namespace RollsMary.Poker.View {
    /// <summary>
    /// Interaction logic for SettleItemSetDtlView.xaml
    /// </summary>
    public partial class PokerSettleItemSetDtlView : BaseCore {
        public PokerSettleItemSetDtlView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerSettleItemSetDtl(null);
            InitializeComponent();
        }

        public PokerSettleItemSetDtlView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerSettleItemSetDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PokerSettleItemSetDtl(null);
        }
    }
}
