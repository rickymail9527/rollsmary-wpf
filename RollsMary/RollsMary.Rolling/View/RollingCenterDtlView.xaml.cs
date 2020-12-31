using RollsMary.Base.View;

namespace RollsMary.Rolling.View {
    /// <summary>
    /// Interaction logic for OneStopServiceDtlView.xaml
    /// </summary>
    public partial class RollingCenterDtlView : BaseCore {

        public RollingCenterDtlView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.RollingCenterDtl(null);
            InitializeComponent();
        }

        public RollingCenterDtlView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.RollingCenterDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RollingCenterDtl(null);
        }
    }
}
