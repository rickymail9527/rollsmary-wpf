using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Description for DepartmentDtl.
    /// </summary>
    public partial class DepartmentDtlView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CompanyDtl class.
        /// </summary>
        public DepartmentDtlView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.DepartmentDtl(null);
            InitializeComponent();
        }

        public DepartmentDtlView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.DepartmentDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.DepartmentDtl(null);
        }
    }
}