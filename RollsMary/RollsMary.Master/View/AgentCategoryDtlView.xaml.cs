using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for AgentCategoryDtlView.xaml
    /// </summary>
    public partial class AgentCategoryDtlView : BaseCore {
        public AgentCategoryDtlView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.AgentCategoryDtl(null);
            InitializeComponent();
        }

        public AgentCategoryDtlView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.AgentCategoryDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentCategoryDtl(null);
        }
    }
}
