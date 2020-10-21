using RollsMary.Base.View;

namespace RollsMary.Rolling.View {

    /// <summary>
    /// Description for CurrencyRateLst.
    /// </summary>
    public partial class ReferrerExChangeCefView : BaseCore {

        public ReferrerExChangeCefView() {
            this.DataContext = ViewModel.ViewModelLocator.ReferrerExChangeCef(null);
            InitializeComponent();
        }

        public ReferrerExChangeCefView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.ReferrerExChangeCef(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            //Counter Rolling use single Instance
        }
    }
}