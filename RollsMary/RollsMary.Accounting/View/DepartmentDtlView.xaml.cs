using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for DepartmentDtlView.xaml
    /// </summary>
    public partial class DepartmentDtlView : BaseCore {
        public DepartmentDtlView() {
            this.DataContext = Accounting.ViewModel.ViewModelLocator.DepartmentDtl(null);
            InitializeComponent();
        }

        public DepartmentDtlView(string pKey = null) {
            this.DataContext = Accounting.ViewModel.ViewModelLocator.DepartmentDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.DepartmentDtl(null);
        }
    }
}
