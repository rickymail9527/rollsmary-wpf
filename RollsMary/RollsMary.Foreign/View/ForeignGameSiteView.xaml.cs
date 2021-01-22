using RollsMary.Base.View;

namespace RollsMary.Foreign.View {
    /// <summary>
    /// Interaction logic for ForeignGameSiteView.xaml
    /// </summary>
    public partial class ForeignGameSiteView : BaseCore {
        public ForeignGameSiteView() {
            this.DataContext = Foreign.ViewModel.ViewModelLocator.ForeignGameSite(null);
            InitializeComponent();
        }

        public ForeignGameSiteView(string pKey = null) {
            this.DataContext = Foreign.ViewModel.ViewModelLocator.ForeignGameSite(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ForeignGameSite(null);
        }
    }
}
