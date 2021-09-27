using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for RollingCentreSpecialSetLstView.xaml
    /// </summary>
    public partial class RollingCentreSpecialSetLstView : BaseCore {
        public RollingCentreSpecialSetLstView() {
            DataContext = Master.ViewModel.ViewModelLocator.RollingCentreSpecialSetLst(null);
            InitializeComponent();
        }
        public RollingCentreSpecialSetLstView(string pKey = null) {
            DataContext = Master.ViewModel.ViewModelLocator.RollingCentreSpecialSetLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            DataContext = ViewModel.ViewModelLocator.RollingCentreSpecialSetLst(null);
        }
    }
}
