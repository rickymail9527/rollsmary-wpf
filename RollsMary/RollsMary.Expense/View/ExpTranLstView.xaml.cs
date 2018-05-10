using RollsMary.Base.View;

namespace RollsMary.Expense.View {
    /// <summary>
    /// 消費->消費管理(List & Dtl在同一個頁面)
    /// Interaction logic for ExpTranLst.xaml
    /// </summary>
    public partial class ExpTranLstView : BaseCore {
        public ExpTranLstView() {
            this.DataContext = Expense.ViewModel.ViewModelLocator.ExpTranLst(null);
            InitializeComponent();
        }

        public ExpTranLstView(string pKey = null) {
            this.DataContext = Expense.ViewModel.ViewModelLocator.ExpTranLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ExpTranLst(null);
        }
    }
}
