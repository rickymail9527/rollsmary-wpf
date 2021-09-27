
using RollsMary.Base.View;

namespace RollsMary.Others.View {
    /// <summary>
    /// Interaction logic for MDAgentTypeApproveView.xaml
    /// </summary>
    public partial class InstantRebateApplTokenCefView : BaseCore {
        public InstantRebateApplTokenCefView() {
            this.DataContext = ViewModel.ViewModelLocator.InstantRebateApplTokenCef(null);
            InitializeComponent();
        }

        public InstantRebateApplTokenCefView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.InstantRebateApplTokenCef(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.InstantRebateApplTokenCef(null);
        }
    }
}
