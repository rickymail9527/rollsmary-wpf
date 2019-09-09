using RollsMary.Base.View;

namespace RollsMary.Poker.View {
    /// <summary>
    /// 戶口資料 > 戶口列表 > 戶口管理
    /// Interaction logic for AgentDtl.xaml
    /// </summary>
    public partial class PokerAgentDtlView : BaseCore {
        public PokerAgentDtlView() {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerAgentDtl(null);
            InitializeComponent();
        }

        public PokerAgentDtlView(string pKey = null) {
            this.DataContext = Poker.ViewModel.ViewModelLocator.PokerAgentDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PokerAgentDtl(null);
        }
    }
}
