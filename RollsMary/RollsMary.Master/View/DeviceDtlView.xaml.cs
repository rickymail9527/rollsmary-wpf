using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for DevicesDtlView.xaml
    /// </summary>
    public partial class DeviceDtlView : BaseCore {
        public DeviceDtlView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.DeviceDtl(null);
            InitializeComponent();
        }

        public DeviceDtlView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.DeviceDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.DeviceDtl(null);
        }
    }
}
