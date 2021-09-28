using RollsMary.Base.View;

namespace RollsMary.Place.View {
    /// <summary>
    /// Description for DepartmentLst.
    /// </summary>
    public partial class CompWinLossTranRatioLstView : BaseCore {

        public CompWinLossTranRatioLstView() {
            this.DataContext = ViewModel.ViewModelLocator.CompWinLossTranRatioLst(null);
            InitializeComponent();
        }

        public CompWinLossTranRatioLstView(string pKey = null) {
            this.DataContext = Place.ViewModel.ViewModelLocator.CompWinLossTranRatioLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CompWinLossTranRatioLst(null);
        }
    }
}