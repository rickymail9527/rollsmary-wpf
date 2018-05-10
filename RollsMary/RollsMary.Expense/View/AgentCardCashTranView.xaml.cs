using RollsMary.Base.View;

namespace RollsMary.Expense.View {
    /// <summary>
    /// 消費->會員卡記錄
    /// Interaction logic for ExpTranCardDtl.xaml
    /// </summary>
    public partial class AgentCardCashTranView : BaseCore {
        public AgentCardCashTranView() {
            this.DataContext = Expense.ViewModel.ViewModelLocator.AgentCardCashTran(null);
            InitializeComponent();
        }

        public AgentCardCashTranView(string pKey = null) {
            this.DataContext = Expense.ViewModel.ViewModelLocator.AgentCardCashTran(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentCardCashTran(null);
        }
    }
}
