using RollsMary.Base.View;


namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for DevicesLstView.xaml
    /// </summary>
    public partial class InActiveAgentWhiteListLstView : BaseCore {
        public InActiveAgentWhiteListLstView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.InActiveAgentWhiteListLst(null);
            InitializeComponent();
        }

        public InActiveAgentWhiteListLstView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.InActiveAgentWhiteListLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.InActiveAgentWhiteListLst(null);
        }
    }
}
