using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for SpecialAgentCategoryDtlView.xaml
    /// </summary>
    public partial class SpecialAgentCategoryDtlView : BaseCore {
        public SpecialAgentCategoryDtlView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.SpecialAgentCategoryDtl(null);
            InitializeComponent();
        }

        public SpecialAgentCategoryDtlView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.SpecialAgentCategoryDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SpecialAgentCategoryDtl(null);
        }
    }
}
