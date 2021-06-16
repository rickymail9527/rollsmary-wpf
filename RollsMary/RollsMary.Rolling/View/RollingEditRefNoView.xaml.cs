using RollsMary.Base.View;

namespace RollsMary.Rolling.View {
    /// <summary>
    /// Interaction logic for RollingCapitalLst.xaml
    /// </summary>
    public partial class RollingEditRefNoView : BaseCore {
        public RollingEditRefNoView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.RollingEditRefNo(null);
            InitializeComponent();
        }

        public RollingEditRefNoView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.RollingEditRefNo(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RollingEditRefNo(null);
        }
    }
}
