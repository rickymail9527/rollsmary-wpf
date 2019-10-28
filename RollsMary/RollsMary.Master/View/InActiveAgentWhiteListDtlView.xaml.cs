using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for AgentCategoryDtlView.xaml
    /// </summary>
    public partial class InActiveAgentWhiteListDtlView : BaseCore {
        public InActiveAgentWhiteListDtlView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.InActiveAgentWhiteListDtl(null);
            InitializeComponent();
        }

        public InActiveAgentWhiteListDtlView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.InActiveAgentWhiteListDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.InActiveAgentWhiteListDtl(null);
        }
    }
}
