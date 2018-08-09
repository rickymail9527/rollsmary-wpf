using RollsMary.Base.View;

namespace RollsMary.Expense.View {
    /// <summary>
    /// 消費->會員卡記錄
    /// Interaction logic for ExpTranCardDtl.xaml
    /// </summary>
    public partial class AgentCardDtlView : BaseCore {
        public AgentCardDtlView() {
            this.DataContext = Expense.ViewModel.ViewModelLocator.AgentCardDtl(null);
            InitializeComponent();
        }

        public AgentCardDtlView(string pKey = null) {
            this.DataContext = Expense.ViewModel.ViewModelLocator.AgentCardDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentCardDtl(null);
        }
    }
}
