using RollsMary.Base.View;

namespace RollsMary.Agent.View.ProfileAgent {
    /// <summary>
    /// Agent 個人化設定首頁
    /// </summary>
    public partial class ProfileAgentMthEndLstView : BaseCore {
        public ProfileAgentMthEndLstView() {
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentMthEndLst(null);
            InitializeComponent();
        }
        public ProfileAgentMthEndLstView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentMthEndLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentMthEndLst(null);
        }
    }
}
