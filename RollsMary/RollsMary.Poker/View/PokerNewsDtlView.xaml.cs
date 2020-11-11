using RollsMary.Base.View;

namespace RollsMary.Poker.View {
    /// <summary>
    /// 戶口資料 > 戶口列表 > 戶口管理
    /// Interaction logic for AgentDtl.xaml
    /// </summary>
    public partial class PokerNewsDtlView : BaseCore {
        public PokerNewsDtlView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerNewsDtl(null);
            InitializeComponent();
        }

        public PokerNewsDtlView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerNewsDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PokerNewsDtl(null);
        }
    }
}
