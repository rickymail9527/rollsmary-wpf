using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for SupCompAllotmentCentralLstView.xaml
    /// </summary>
    public partial class SupCompAllotmentCentralLstView : BaseCore {
        public SupCompAllotmentCentralLstView() {
            this.DataContext = ViewModel.ViewModelLocator.SupCompAllotmentCentralLst(null);
            InitializeComponent();
        }

        public SupCompAllotmentCentralLstView(string key) {
            this.DataContext = ViewModel.ViewModelLocator.SupCompAllotmentCentralLst(key);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SupCompAllotmentCentralLst(null);
        }
    }
}
