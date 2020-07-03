using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for BalanceSheetView.xaml
    /// </summary>
    public partial class BalanceSheetView : BaseCore {
        public BalanceSheetView() {
            this.DataContext = Accounting.ViewModel.ViewModelLocator.BalanceSheet(null);
            InitializeComponent();
        }

        public BalanceSheetView(string pKey = null) {
            this.DataContext = Accounting.ViewModel.ViewModelLocator.BalanceSheet(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.BalanceSheet(null);
        }
    }
}
