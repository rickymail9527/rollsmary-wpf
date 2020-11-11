using RollsMary.Base.View;

namespace RollsMary.Expense.View {
    /// <summary>
    /// 消費->卡消費管理Dtl
    /// Interaction logic for ExpTranCardDtl.xaml
    /// </summary>
    public partial class ExpTranCardDtlView : BaseCore {
        public ExpTranCardDtlView() {
            this.DataContext = Expense.ViewModel.ViewModelLocator.ExpTranCardDtl(null);
            InitializeComponent();
        }

        public ExpTranCardDtlView(string pKey = null) {
            this.DataContext = Expense.ViewModel.ViewModelLocator.ExpTranCardDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ExpTranCardDtl(null);
        }


    }
}
