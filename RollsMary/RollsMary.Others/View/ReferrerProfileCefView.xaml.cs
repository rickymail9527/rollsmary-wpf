using RollsMary.Base.View;

namespace RollsMary.Others.View {

    /// <summary>
    /// Description for CurrencyRateLst.
    /// </summary>
    public partial class ReferrerProfileCefView : BaseCore {

        public ReferrerProfileCefView() {
            this.DataContext = ViewModel.ViewModelLocator.ReferrerProfileCef(null);
            InitializeComponent();
        }

        public ReferrerProfileCefView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.ReferrerProfileCef(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ReferrerProfileCef(null);
        }
    }
}