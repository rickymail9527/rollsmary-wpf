using RollsMary.Base.View;

namespace RollsMary.Place.View {
    /// <summary>
    /// Description for CompanyLst.
    /// </summary>
    public partial class CompWinLossTranLstView : BaseCore {

        public CompWinLossTranLstView() {
            this.DataContext = Place.ViewModel.ViewModelLocator.CompWinLossTranLst(null);
            InitializeComponent();
        }

        public CompWinLossTranLstView(string pKey = null) {
            this.DataContext = Place.ViewModel.ViewModelLocator.CompWinLossTranLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CompWinLossTranLst(null);
        }
    }
}