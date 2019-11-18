using RollsMary.Base.View;

namespace RollsMary.Others.View {

    /// <summary>
    /// Description for CurrencyRateLst.
    /// </summary>
    public partial class ApprovalCefView : BaseCore {

        public ApprovalCefView() {
            this.DataContext = ViewModel.ViewModelLocator.ApprovalCef(null);
            InitializeComponent();
        }

        public ApprovalCefView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.ApprovalCef(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ApprovalCef(null);
        }
    }
}