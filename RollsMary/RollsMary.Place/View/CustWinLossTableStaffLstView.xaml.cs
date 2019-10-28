using RollsMary.Base.View;

namespace RollsMary.Place.View {
    /// <summary>
    /// 枱號跟單員工管理.
    /// </summary>
    public partial class CustWinLossTableStaffLstView : BaseCore {

        public CustWinLossTableStaffLstView() {
            this.DataContext = Place.ViewModel.ViewModelLocator.CustWinLossTableStaffLst(null);
            InitializeComponent();
        }

        public CustWinLossTableStaffLstView(string pKey = null) {
            this.DataContext = Place.ViewModel.ViewModelLocator.CustWinLossTableStaffLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CustWinLossTableStaffLst(null);
        }
    }
}