using RollsMary.Base.View;

namespace RollsMary.Place.View {
    /// <summary>
    /// Description for CompanyDtl.
    /// </summary>
    public partial class CompWinLossTranDtlView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CompanyDtl class.
        /// </summary>
        public CompWinLossTranDtlView() {
            this.DataContext = Place.ViewModel.ViewModelLocator.CompWinLossTranDtl(null);
            InitializeComponent();
        }

        public CompWinLossTranDtlView(string pKey = null) {
            this.DataContext = Place.ViewModel.ViewModelLocator.CompWinLossTranDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CompWinLossTranDtl(null);
        }
    }
}