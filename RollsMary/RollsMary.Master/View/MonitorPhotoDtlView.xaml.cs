using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for MonitorPhotoDtlView.xaml
    /// </summary>
    public partial class MonitorPhotoDtlView : BaseCore {
        public MonitorPhotoDtlView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.MonitorPhotoDtl(null);
            InitializeComponent();
        }
        public MonitorPhotoDtlView(string pKey) {
            this.DataContext = Master.ViewModel.ViewModelLocator.MonitorPhotoDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.MonitorPhotoDtl(null);
        }
    }
}
