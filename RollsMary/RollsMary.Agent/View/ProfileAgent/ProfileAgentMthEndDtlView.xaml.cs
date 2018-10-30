using RollsMary.Base.View;

namespace RollsMary.Agent.View.ProfileAgent {
    /// <summary>
    /// 
    /// </summary>
    public partial class ProfileAgentMthEndDtlView : BaseCore {
        public ProfileAgentMthEndDtlView() {
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentMthEndDtl(null);
            InitializeComponent();
        }
        public ProfileAgentMthEndDtlView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentMthEndDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentMthEndDtl(null);
        }
    }
}
