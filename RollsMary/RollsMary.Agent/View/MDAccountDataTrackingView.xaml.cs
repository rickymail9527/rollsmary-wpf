using RollsMary.Base.View;


namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for MDAccountDataTrackingView.xaml
    /// </summary>
    public partial class MDAccountDataTrackingView : BaseCore {
        public MDAccountDataTrackingView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.MDAccountDataTracking(null);
            InitializeComponent();
        }

        public MDAccountDataTrackingView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.MDAccountDataTracking(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.MDAccountDataTracking(null);
        }
    }
}
