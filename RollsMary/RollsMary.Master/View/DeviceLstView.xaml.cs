using RollsMary.Base.View;


namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for DevicesLstView.xaml
    /// </summary>
    public partial class DeviceLstView : BaseCore {
        public DeviceLstView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.DeviceLst(null);
            InitializeComponent();
        }

        public DeviceLstView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.DeviceLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.DeviceLst(null);
        }
    }
}
