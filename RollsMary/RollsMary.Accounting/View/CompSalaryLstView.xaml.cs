using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for FxRateLstView.xaml
    /// </summary>
    public partial class CompSalaryLstView : BaseCore {
        public CompSalaryLstView() {
            this.DataContext = ViewModel.ViewModelLocator.CompSalaryLst(null);
            InitializeComponent();
        }

        public CompSalaryLstView(string key) {
            this.DataContext = ViewModel.ViewModelLocator.CompSalaryLst(key);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CompSalaryLst(null);
        }
    }
}
