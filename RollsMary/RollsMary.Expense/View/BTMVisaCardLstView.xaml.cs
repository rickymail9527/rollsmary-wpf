using RollsMary.Base.View;

namespace RollsMary.Expense.View {
    /// <summary>
    /// 會員卡管理
    /// Interaction logic for AgentCardLstView.xaml
    /// </summary>
    public partial class BTMVisaCardLstView : BaseCore {
        public BTMVisaCardLstView() {
            this.DataContext = Expense.ViewModel.ViewModelLocator.BTMVisaCardLst(null);
            InitializeComponent();
        }

        public BTMVisaCardLstView(string pKey = null) {
            this.DataContext = Expense.ViewModel.ViewModelLocator.BTMVisaCardLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.BTMVisaCardLst(null);
        }
    }
}
