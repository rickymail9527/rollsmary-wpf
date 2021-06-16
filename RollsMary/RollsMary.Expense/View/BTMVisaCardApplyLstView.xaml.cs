using RollsMary.Base.View;

namespace RollsMary.Expense.View {
    /// <summary>
    /// 會員卡管理
    /// Interaction logic for AgentCardLstView.xaml
    /// </summary>
    public partial class BTMVisaCardApplyLstView : BaseCore {
        public BTMVisaCardApplyLstView() {
            this.DataContext = Expense.ViewModel.ViewModelLocator.BTMVisaCardApplyLst(null);
            InitializeComponent();
        }

        public BTMVisaCardApplyLstView(string pKey = null) {
            this.DataContext = Expense.ViewModel.ViewModelLocator.BTMVisaCardApplyLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.BTMVisaCardApplyLst(null);
        }
    }
}
