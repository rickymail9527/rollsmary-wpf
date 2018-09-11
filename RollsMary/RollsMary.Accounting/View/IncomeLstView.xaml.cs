using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for FxRateLstView.xaml
    /// </summary>
    public partial class IncomeLstView : BaseCore {
        public IncomeLstView() {
            this.DataContext = ViewModel.ViewModelLocator.IncomeLst(null);
            InitializeComponent();
        }

        public IncomeLstView(string key) {
            this.DataContext = ViewModel.ViewModelLocator.IncomeLst(key);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.IncomeLst(null);
        }
    }
}
