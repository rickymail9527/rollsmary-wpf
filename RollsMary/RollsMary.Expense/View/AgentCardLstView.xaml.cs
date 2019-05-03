using RollsMary.Base.View;

namespace RollsMary.Expense.View {
    /// <summary>
    /// 會員卡管理
    /// Interaction logic for AgentCardLstView.xaml
    /// </summary>
    public partial class AgentCardLstView : BaseCore {
        public AgentCardLstView() {
            this.DataContext = Expense.ViewModel.ViewModelLocator.AgentCardLst(null);
            InitializeComponent();
        }

        public AgentCardLstView(string pKey = null) {
            this.DataContext = Expense.ViewModel.ViewModelLocator.AgentCardLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentCardLst(null);
        }
    }
}
