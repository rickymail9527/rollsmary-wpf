using RollsMary.Base.View;

namespace RollsMary.Store.View {
    /// <summary>
    /// Description for FinancialCentreView.
    /// </summary>
    public partial class FinancialCentreView : BaseCore {

        public FinancialCentreView() {
            this.DataContext = Store.ViewModel.ViewModelLocator.FinancialCentre(null);
            InitializeComponent();
        }

        public FinancialCentreView(string pKey = null) {
            this.DataContext = Store.ViewModel.ViewModelLocator.FinancialCentre(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.FinancialCentre(null);
        }
    }
}