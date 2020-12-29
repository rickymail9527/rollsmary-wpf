using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Description for CompanyDtl.
    /// </summary>
    public partial class SysSMSEditView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CompanyDtl class.
        /// </summary>
        public SysSMSEditView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.SysSMSEdit(null);
            InitializeComponent();
        }

        public SysSMSEditView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.SysSMSEdit(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SysSMSEdit(null);
        }
    }
}