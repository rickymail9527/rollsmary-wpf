using RollsMary.Base.View;

namespace RollsMary.Foreign.View {
    /// <summary>
    /// Interaction logic for ForeignGameSiteLstView.xaml
    /// </summary>
    public partial class ForeignGameSiteLstView : BaseCore {
        public ForeignGameSiteLstView() {
            this.DataContext = Foreign.ViewModel.ViewModelLocator.ForeignGameSiteLst(null);
            InitializeComponent();
        }

        public ForeignGameSiteLstView(string pKey = null) {
            this.DataContext = Foreign.ViewModel.ViewModelLocator.ForeignGameSiteLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ForeignGameSiteLst(null);
        }
    }
}
