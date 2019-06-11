using RollsMary.Base.View;

namespace RollsMary.Expense.View {
    /// <summary>
    /// 消費->欠前消費管理(List & Dtl在同一個頁面)
    /// Interaction logic for ExpTranOtherLst.xaml
    /// </summary>
    public partial class ExpTranOtherLstView : BaseCore {
        public ExpTranOtherLstView() {
            this.DataContext = Expense.ViewModel.ViewModelLocator.ExpTranOtherLst(null);
            InitializeComponent();
        }

        public ExpTranOtherLstView(string pKey = null) {
            this.DataContext = Expense.ViewModel.ViewModelLocator.ExpTranOtherLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ExpTranOtherLst(null);
        }
    }
}
