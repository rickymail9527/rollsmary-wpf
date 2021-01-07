using RollsMary.Base.View;

namespace RollsMary.Expense.View {
    /// <summary>
    /// 消費->會員卡臨時信用額
    /// Interaction logic for ExpTranCardDtl.xaml
    /// </summary>
    public partial class AgentCardCreditTranView : BaseCore {
        public AgentCardCreditTranView() {
            this.DataContext = Expense.ViewModel.ViewModelLocator.AgentCardCreditTran(null);
            InitializeComponent();
        }

        public AgentCardCreditTranView(string pKey = null) {
            this.DataContext = Expense.ViewModel.ViewModelLocator.AgentCardCreditTran(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentCardCreditTran(null);
        }
    }
}
