using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Description for CompanyDtl.
    /// </summary>
    public partial class SpecialSMSEditView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CompanyDtl class.
        /// </summary>
        public SpecialSMSEditView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.SpecialSMSEdit(null);
            InitializeComponent();
        }

        public SpecialSMSEditView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.SpecialSMSEdit(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SpecialSMSEdit(null);
        }
    }
}