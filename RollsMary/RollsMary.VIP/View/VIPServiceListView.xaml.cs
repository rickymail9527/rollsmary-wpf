using RollsMary.Base.View;

namespace RollsMary.VIP.View {
    /// <summary>
    /// Interaction logic for VIPServiceListView.xaml
    /// </summary>
    public partial class VIPServiceListView : BaseCore {
        public VIPServiceListView() {
            this.DataContext = ViewModel.ViewModelLocator.VIPServiceListView(null);
            InitializeComponent();
        }
        public VIPServiceListView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.VIPServiceListView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.VIPServiceListView(null);
        }
    }
}
