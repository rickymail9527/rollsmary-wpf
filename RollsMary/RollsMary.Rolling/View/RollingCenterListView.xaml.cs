using RollsMary.Base.View;

namespace RollsMary.Rolling.View {
    /// <summary>
    /// Interaction logic for OneStopServiceView.xaml
    /// </summary>
    public partial class RollingCenterListView : BaseCore {

        public RollingCenterListView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.RollingCenterList(null);
            InitializeComponent();
        }

        public RollingCenterListView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.RollingCenterList(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RollingCenterList(null);
        }

        
    }
}
