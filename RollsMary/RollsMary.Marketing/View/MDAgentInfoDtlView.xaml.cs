using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Interaction logic for MDAgentInfoDtlView.xaml
    /// </summary>
    public partial class MDAgentInfoDtlView : BaseCore {
        public MDAgentInfoDtlView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDAgentInfoDtlView(null);
            InitializeComponent();
        }

        public MDAgentInfoDtlView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDAgentInfoDtlView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDAgentInfoDtlView(null);
        }


    }
}
