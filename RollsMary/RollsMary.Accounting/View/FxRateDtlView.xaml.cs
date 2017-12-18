using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for FxRateDtlView.xaml
    /// </summary>
    public partial class FxRateDtlView : BaseCore {
        public FxRateDtlView() {
            this.DataContext = ViewModel.ViewModelLocator.FxRateDtl(null);
            InitializeComponent();
        }

        public FxRateDtlView(string key = null) {
            this.DataContext = ViewModel.ViewModelLocator.FxRateDtl(key);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.FxRateDtl(null);
        }
    }
}
