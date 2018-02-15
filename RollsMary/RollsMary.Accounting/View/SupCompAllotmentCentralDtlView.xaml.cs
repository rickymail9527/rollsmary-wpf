using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for SupCompAllotmentCentralDtlView.xaml
    /// </summary>
    public partial class SupCompAllotmentCentralDtlView : BaseCore {
        public SupCompAllotmentCentralDtlView() {
            this.DataContext = ViewModel.ViewModelLocator.SupCompAllotmentCentralDtl(null);
            InitializeComponent();
        }

        public SupCompAllotmentCentralDtlView(string key = null) {
            this.DataContext = ViewModel.ViewModelLocator.SupCompAllotmentCentralDtl(key);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SupCompAllotmentCentralDtl(null);
        }
    }
}
