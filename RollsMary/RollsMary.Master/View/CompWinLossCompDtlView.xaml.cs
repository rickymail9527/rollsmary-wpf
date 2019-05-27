using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Description for DepartmentDtl.
    /// </summary>
    public partial class CompWinLossCompDtlView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CompanyDtl class.
        /// </summary>
        public CompWinLossCompDtlView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.CompWinLossCompDtl(null);
            InitializeComponent();
        }

        public CompWinLossCompDtlView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.CompWinLossCompDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CompWinLossCompDtl(null);
        }
    }
}