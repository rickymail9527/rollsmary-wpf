using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for FxRateDtlView.xaml
    /// </summary>
    public partial class MiscDtlView : BaseCore {
        public MiscDtlView() {
            this.DataContext = ViewModel.ViewModelLocator.MiscDtl(null);
            InitializeComponent();
        }

        public MiscDtlView(string key = null) {
            this.DataContext = ViewModel.ViewModelLocator.MiscDtl(key);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.MiscDtl(null);
        }
    }
}
