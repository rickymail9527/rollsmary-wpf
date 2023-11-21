using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Description for RoleTargetDtl.
    /// </summary>
    public partial class KPICommSetDtlView : BaseCore {
        public KPICommSetDtlView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.KPICommSetDtlView(null);
            InitializeComponent();
        }

        public KPICommSetDtlView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.KPICommSetDtlView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.KPICommSetDtlView(null);
        }
    }
}