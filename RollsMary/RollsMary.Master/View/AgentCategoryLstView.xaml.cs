using RollsMary.Base.View;


namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for DevicesLstView.xaml
    /// </summary>
    public partial class AgentCategoryLstView : BaseCore {
        public AgentCategoryLstView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.AgentCategoryLst(null);
            InitializeComponent();
        }

        public AgentCategoryLstView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.AgentCategoryLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentCategoryLst(null);
        }
    }
}
