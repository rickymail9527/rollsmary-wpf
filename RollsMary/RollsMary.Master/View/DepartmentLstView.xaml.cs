using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Description for DepartmentLst.
    /// </summary>
    public partial class DepartmentLstView : BaseCore {

        public DepartmentLstView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.DepartmentLst(null);
            InitializeComponent();
        }

        public DepartmentLstView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.DepartmentLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.DepartmentLst(null);
        }
    }
}