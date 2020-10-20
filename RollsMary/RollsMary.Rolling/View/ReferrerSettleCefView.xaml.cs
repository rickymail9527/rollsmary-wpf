using RollsMary.Base.View;

namespace RollsMary.Rolling.View {

    /// <summary>
    /// Description for CurrencyRateLst.
    /// </summary>
    public partial class ReferrerSettleCefView : BaseCore {

        public ReferrerSettleCefView() {
            this.DataContext = ViewModel.ViewModelLocator.ReferrerSettleCef(null);
            InitializeComponent();
        }

        public ReferrerSettleCefView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.ReferrerSettleCef(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            //Counter Rolling use single Instance
        }
    }
}