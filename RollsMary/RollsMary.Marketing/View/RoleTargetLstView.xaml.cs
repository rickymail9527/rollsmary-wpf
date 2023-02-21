using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Description for RoleTargetLstView.
    /// </summary>
    public partial class RoleTargetLstView : BaseCore {

        public RoleTargetLstView() {
            this.DataContext = ViewModel.ViewModelLocator.RoleTargetLstView(null);
            InitializeComponent();
        }

        public RoleTargetLstView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.RoleTargetLstView(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RoleTargetLstView(null);
        }
    }
}