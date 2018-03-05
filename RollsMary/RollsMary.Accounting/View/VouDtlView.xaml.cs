using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for VouDtlView.xaml
    /// </summary>
    public partial class VouDtlView : BaseCore {
        public VouDtlView() {
            this.DataContext = Accounting.ViewModel.ViewModelLocator.VouDtl(null);
            InitializeComponent();
        }

        public VouDtlView(string key) {
            this.DataContext = Accounting.ViewModel.ViewModelLocator.VouDtl(key);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.VouDtl(null);
        }
    }
}
