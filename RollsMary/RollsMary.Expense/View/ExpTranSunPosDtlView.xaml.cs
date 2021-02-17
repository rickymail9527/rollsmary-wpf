using RollsMary.Base.View;

namespace RollsMary.Expense.View {
    /// <summary>
    /// Interaction logic for ExpTranSunPosDtlView.xaml
    /// </summary>
    public partial class ExpTranSunPosDtlView : BaseCore {
        public ExpTranSunPosDtlView() {
            this.DataContext = Expense.ViewModel.ViewModelLocator.ExpTranSunPosDtl(null);
            InitializeComponent();
        }

        public ExpTranSunPosDtlView(string pKey = null) {
            this.DataContext = Expense.ViewModel.ViewModelLocator.ExpTranSunPosDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ExpTranSunPosDtl(null);
        }
    }
}
