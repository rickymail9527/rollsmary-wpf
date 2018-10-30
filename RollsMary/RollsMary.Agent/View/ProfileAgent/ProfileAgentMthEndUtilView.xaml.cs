using RollsMary.Base.View;


namespace RollsMary.Agent.View.ProfileAgent {
    /// <summary>
    /// Interaction logic for ProfileAgentMthEndUtilView.xaml
    /// </summary>
    public partial class ProfileAgentMthEndUtilView : BaseCore {
        public ProfileAgentMthEndUtilView() {
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentMthEndUtil(null);
            InitializeComponent();
        }

        public ProfileAgentMthEndUtilView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentMthEndUtil(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentMthEndUtil(null);
        }
    }
}
