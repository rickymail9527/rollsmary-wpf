using RollsMary.Base.View;

namespace RollsMary.Rolling.View {

    /// <summary>
    /// Description for CurrencyRateLst.
    /// </summary>
    public partial class ReferrerCefView : BaseCore {

        public ReferrerCefView() {
            this.DataContext = ViewModel.ViewModelLocator.ReferrerCef(null);
            InitializeComponent();
        }

        public ReferrerCefView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.ReferrerCef(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            //Counter Rolling use single Instance
        }
    }
}