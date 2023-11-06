using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Description for RoleTargetLstView.
    /// </summary>
    public partial class KPICommSetLstView : BaseCore {

        public KPICommSetLstView() {
            this.DataContext = ViewModel.ViewModelLocator.KPICommSetLstView(null);
            InitializeComponent();
        }

        public KPICommSetLstView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.KPICommSetLstView(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.KPICommSetLstView(null);
        }
    }
}