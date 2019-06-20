using RollsMary.Base.View;

namespace RollsMary.EMI.View {

    /// <summary>
    /// Description for PopupActionBy.
    /// </summary>
    public partial class UsrCapitalTranDtlView : BaseCore {

        public UsrCapitalTranDtlView() {
            this.DataContext = EMI.ViewModel.ViewModelLocator.UsrCapitalTranDtlView(null);
            InitializeComponent();
        }

        public UsrCapitalTranDtlView(string pKey = null) {
            this.DataContext = EMI.ViewModel.ViewModelLocator.UsrCapitalTranDtlView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.UsrCapitalTranDtlView(null);
        }
    }
}