using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Description for CompanyDtl.
    /// </summary>
    public partial class CompanyDtlView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CompanyDtl class.
        /// </summary>
        public CompanyDtlView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.CompanyDtl(null);
            InitializeComponent();
        }

        public CompanyDtlView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.CompanyDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CompanyDtl(null);
        }
    }
}