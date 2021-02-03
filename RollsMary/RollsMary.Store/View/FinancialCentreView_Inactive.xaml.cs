using RollsMary.Base.View;

namespace RollsMary.Store.View {
    /// <summary>
    /// Description for FinancialCentreView_Inactive.
    /// </summary>
    public partial class FinancialCentreView_Inactive : BaseCore {

        public FinancialCentreView_Inactive() {
            this.DataContext = Store.ViewModel.ViewModelLocator.FinancialCentre_Inactive(null);
            InitializeComponent();
        }

        public FinancialCentreView_Inactive(string pKey = null) {
            this.DataContext = Store.ViewModel.ViewModelLocator.FinancialCentre_Inactive(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.FinancialCentre_Inactive(null);
        }
    }
}