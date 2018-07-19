using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Interaction logic for CRMContactTranLstView.xaml
    /// </summary>
    public partial class AgentAppointDinnerView : BaseCore {
        public AgentAppointDinnerView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.AgentAppointDinnerView(null);
            InitializeComponent();
        }

        public AgentAppointDinnerView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.AgentAppointDinnerView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.AgentAppointDinnerView(null);
        }
    }
}
