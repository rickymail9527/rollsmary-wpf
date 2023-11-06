using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for ChartOfAccDtlView.xaml
    /// </summary>
    public partial class ChartOfAccDtlView : BaseCore {
        public ChartOfAccDtlView() {
            this.DataContext = Accounting.ViewModel.ViewModelLocator.ChartOfAccDtl(null);
            InitializeComponent();
        }

        public ChartOfAccDtlView(string pKey = null) {
            this.DataContext = Accounting.ViewModel.ViewModelLocator.ChartOfAccDtl(null);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ChartOfAccDtl(null);
        }
    }
}
