using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Description for RoleTargetDtl.
    /// </summary>
    public partial class RoleTargetDtlView : BaseCore {
        public RoleTargetDtlView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.RoleTargetDtlView(null);
            InitializeComponent();
        }

        public RoleTargetDtlView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.RoleTargetDtlView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RoleTargetDtlView(null);
        }
    }
}