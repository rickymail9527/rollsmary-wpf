

using RollsMary.Base.View;

namespace RollsMary.VIP.View {
    /// <summary>
    /// Interaction logic for VIPRealTimeWorkListView.xaml
    /// </summary>
    public partial class VIPRealTimeWorkListView : BaseCore {
        public VIPRealTimeWorkListView() {
            this.DataContext = ViewModel.ViewModelLocator.VIPRealTimeWorkList(null);
            InitializeComponent();
        }
        public VIPRealTimeWorkListView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.VIPRealTimeWorkList(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.VIPRealTimeWorkList(null);
        }
    }
}
