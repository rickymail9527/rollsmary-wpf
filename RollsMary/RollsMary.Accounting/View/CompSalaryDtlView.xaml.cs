using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for FxRateDtlView.xaml
    /// </summary>
    public partial class CompSalaryDtlView : BaseCore {
        public CompSalaryDtlView() {
            this.DataContext = ViewModel.ViewModelLocator.CompSalaryDtl(null);
            InitializeComponent();
        }

        public CompSalaryDtlView(string key = null) {
            this.DataContext = ViewModel.ViewModelLocator.CompSalaryDtl(key);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CompSalaryDtl(null);
        }
    }
}
