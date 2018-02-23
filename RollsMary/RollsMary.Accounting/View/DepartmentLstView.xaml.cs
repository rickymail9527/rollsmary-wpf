using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for DepartmentLstView.xaml
    /// </summary>
    public partial class DepartmentLstView : BaseCore {
        public DepartmentLstView() {
            this.DataContext = Accounting.ViewModel.ViewModelLocator.DepartmentLst(null);
            InitializeComponent();
        }

        public DepartmentLstView(string pKey = null) {
            this.DataContext = Accounting.ViewModel.ViewModelLocator.DepartmentLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.DepartmentLst(null);
        }
    }
}
