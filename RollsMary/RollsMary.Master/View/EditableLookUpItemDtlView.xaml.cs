using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Description for DepartmentDtl.
    /// </summary>
    public partial class EditableLookUpItemDtlView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CompanyDtl class.
        /// </summary>
        public EditableLookUpItemDtlView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.EditableLookUpItemDtl(null);
            InitializeComponent();
        }

        public EditableLookUpItemDtlView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.EditableLookUpItemDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.EditableLookUpItemDtl(null);
        }
    }
}