using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for FxRateLstView.xaml
    /// </summary>
    public partial class FxRateLstView : BaseCore {
        public FxRateLstView() {
            this.DataContext = ViewModel.ViewModelLocator.FxRateLst(null);
            InitializeComponent();
        }

        public FxRateLstView(string key) {
            this.DataContext = ViewModel.ViewModelLocator.FxRateLst(key);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.FxRateLst(null);
        }
    }
}
