using RollsMary.Base.View;

namespace RollsMary.Rolling.View {
    /// <summary>
    /// Interaction logic for RollingCapitalLst.xaml
    /// </summary>
    public partial class RollingCapitalLstView : BaseCore {
        public RollingCapitalLstView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.RollingCapitalLst(null);
            InitializeComponent();
        }

        public RollingCapitalLstView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.RollingCapitalLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RollingCapitalLst(null);
        }
    }
}
