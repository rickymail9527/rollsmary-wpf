using RollsMary.Base.View;

namespace RollsMary.Foreign.View {
    /// <summary>
    /// Interaction logic for ForeignGameSiteDtlView.xaml
    /// </summary>
    public partial class ForeignGameSiteDtlView : BaseCore {
        public ForeignGameSiteDtlView() {
            this.DataContext = Foreign.ViewModel.ViewModelLocator.ForeignGameSiteDtl(null);
            InitializeComponent();
        }

        public ForeignGameSiteDtlView(string pKey = null) {
            this.DataContext = Foreign.ViewModel.ViewModelLocator.ForeignGameSiteDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ForeignGameSiteDtl(null);
        }
    }
}
