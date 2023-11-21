using RollsMary.Base.View;

namespace RollsMary.Others.View {
    /// <summary>
    /// Interaction logic for TelbApprovalDtlView.xaml
    /// </summary>
    public partial class CustExternalRollApprovalView : BaseCore {
        public CustExternalRollApprovalView() {
            this.DataContext = Others.ViewModel.ViewModelLocator.CustExternalRollApproval(null);
            InitializeComponent();
        }

        public CustExternalRollApprovalView(string pKey = null) {
            this.DataContext = Others.ViewModel.ViewModelLocator.CustExternalRollApproval(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CustExternalRollApproval(null);
        }
    }
}
