using RollsMary.Base.View;

namespace RollsMary.Place.View {
    /// <summary>
    /// Description for DepartmentDtl.
    /// </summary>
    public partial class CompWinLossTranRatioDtlView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CompanyDtl class.
        /// </summary>
        public CompWinLossTranRatioDtlView() {
            this.DataContext = ViewModel.ViewModelLocator.CompWinLossTranRatioDtl(null);
            InitializeComponent();
        }

        public CompWinLossTranRatioDtlView(string pKey = null) {
            this.DataContext = Place.ViewModel.ViewModelLocator.CompWinLossTranRatioDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CompWinLossTranRatioDtl(null);
        }
    }
}