using RollsMary.Base.View;

namespace RollsMary.Expense.View {
    /// <summary>
    /// 卡消費管理
    /// Interaction logic for ExpTranCardLst.xaml
    /// </summary>
    public partial class ExpTranCardLstView : BaseCore {
        public ExpTranCardLstView() {
            this.DataContext = Expense.ViewModel.ViewModelLocator.ExpTranCardLst(null);
            InitializeComponent();
        }

        public ExpTranCardLstView(string pKey = null) {
            this.DataContext = Expense.ViewModel.ViewModelLocator.ExpTranCardLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ExpTranCardLst(null);
        }
    }
}
