using RollsMary.Base.View;

namespace RollsMary.Expense.View {
    /// <summary>
    /// Interaction logic for ExpTranSunPosLstView.xaml
    /// </summary>
    public partial class ExpTranSunPosLstView : BaseCore {
        public ExpTranSunPosLstView() {
            this.DataContext = Expense.ViewModel.ViewModelLocator.ExpTranSunPosLst(null);
            InitializeComponent();
        }

        public ExpTranSunPosLstView(string pKey = null) {
            this.DataContext = Expense.ViewModel.ViewModelLocator.ExpTranSunPosLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ExpTranSunPosLst(null);
        }
    }
}
