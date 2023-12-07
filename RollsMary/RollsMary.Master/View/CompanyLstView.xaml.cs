using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Description for CompanyLst.
    /// </summary>
    public partial class CompanyLstView : BaseCore {

        public CompanyLstView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.CompanyLst(null);
            InitializeComponent();
        }

        public CompanyLstView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.CompanyLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CompanyLst(null);
        }
    }
}