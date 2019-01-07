using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for VouLstView.xaml
    /// </summary>
    public partial class VouLstView : BaseCore {
        public VouLstView() {
            this.DataContext = Accounting.ViewModel.ViewModelLocator.VouLst(null);
            InitializeComponent();
        }

        public VouLstView(string pKey = null) {
            this.DataContext = Accounting.ViewModel.ViewModelLocator.VouLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.VouLst(null);
        }
    }
}
