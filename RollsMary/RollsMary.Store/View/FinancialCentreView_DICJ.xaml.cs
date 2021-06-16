using RollsMary.Base.View;

namespace RollsMary.Store.View {
    /// <summary>
    /// Description for FinancialCentreView_DICJ.
    /// </summary>
    public partial class FinancialCentreView_DICJ : BaseCore {

        public FinancialCentreView_DICJ() {
            this.DataContext = Store.ViewModel.ViewModelLocator.FinancialCentre_DICJ(null);
            InitializeComponent();
        }

        public FinancialCentreView_DICJ(string pKey = null) {
            this.DataContext = Store.ViewModel.ViewModelLocator.FinancialCentre_DICJ(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.FinancialCentre_DICJ(null);
        }
    }
}