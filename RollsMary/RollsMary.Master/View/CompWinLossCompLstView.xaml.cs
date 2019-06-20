using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Description for DepartmentLst.
    /// </summary>
    public partial class CompWinLossCompLstView : BaseCore {

        public CompWinLossCompLstView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.CompWinLossCompLst(null);
            InitializeComponent();
        }

        public CompWinLossCompLstView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.CompWinLossCompLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CompWinLossCompLst(null);
        }
    }
}