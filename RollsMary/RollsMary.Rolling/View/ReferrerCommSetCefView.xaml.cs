using RollsMary.Base.View;

namespace RollsMary.Rolling.View {

    /// <summary>
    /// Description for CurrencyRateLst.
    /// </summary>
    public partial class ReferrerCommSetCefView : BaseCore {

        public ReferrerCommSetCefView() {
            this.DataContext = ViewModel.ViewModelLocator.ReferrerCommSetCef(null);
            InitializeComponent();
        }

        public ReferrerCommSetCefView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.ReferrerCommSetCef(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            //Counter Rolling use single Instance
        }
    }
}