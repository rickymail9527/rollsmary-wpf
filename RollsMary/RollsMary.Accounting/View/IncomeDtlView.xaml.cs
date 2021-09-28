using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for FxRateDtlView.xaml
    /// </summary>
    public partial class IncomeDtlView : BaseCore {
        public IncomeDtlView() {
            this.DataContext = ViewModel.ViewModelLocator.IncomeDtl(null);
            InitializeComponent();
        }

        public IncomeDtlView(string key = null) {
            this.DataContext = ViewModel.ViewModelLocator.IncomeDtl(key);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.IncomeDtl(null);
        }
    }
}
