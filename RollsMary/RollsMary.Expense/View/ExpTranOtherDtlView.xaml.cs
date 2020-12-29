using RollsMary.Base.View;

namespace RollsMary.Expense.View {
    /// <summary>
    /// Interaction logic for ExpTranOtherDtlView.xaml
    /// </summary>
    public partial class ExpTranOtherDtlView : BaseCore {
        public ExpTranOtherDtlView() {
            this.DataContext = Expense.ViewModel.ViewModelLocator.ExpTranOtherDtl(null);
            InitializeComponent();
        }

        public ExpTranOtherDtlView(string pKey = null) {
            this.DataContext = Expense.ViewModel.ViewModelLocator.ExpTranOtherDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ExpTranOtherDtl(null);
        }
    }
}
