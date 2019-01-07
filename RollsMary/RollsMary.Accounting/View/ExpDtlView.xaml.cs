using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for FxRateDtlView.xaml
    /// </summary>
    public partial class ExpDtlView : BaseCore {
        public ExpDtlView() {
            this.DataContext = ViewModel.ViewModelLocator.ExpDtl(null);
            InitializeComponent();
        }

        public ExpDtlView(string key = null) {
            this.DataContext = ViewModel.ViewModelLocator.ExpDtl(key);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ExpDtl(null);
        }
    }
}
