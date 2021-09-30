using RollsMary.Base.View;


namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for DevicesLstView.xaml
    /// </summary>
    public partial class SpecialAgentCategoryLstView : BaseCore {
        public SpecialAgentCategoryLstView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.SpecialAgentCategoryLst(null);
            InitializeComponent();
        }

        public SpecialAgentCategoryLstView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.SpecialAgentCategoryLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SpecialAgentCategoryLst(null);
        }
    }
}
