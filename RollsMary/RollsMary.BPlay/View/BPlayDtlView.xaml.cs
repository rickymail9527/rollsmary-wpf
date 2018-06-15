using RollsMary.Base.View;

namespace RollsMary.BPlay.View {
    /// <summary>
    /// Description for CreditControlLst.
    /// </summary>
    public partial class BPlayDtlView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CreditControlLst class.
        /// </summary>

        public BPlayDtlView() {
            this.DataContext = BPlay.ViewModel.ViewModelLocator.BPlayDtl(null);
            InitializeComponent();
        }

        public BPlayDtlView(string pKey = null) {
            this.DataContext = BPlay.ViewModel.ViewModelLocator.BPlayDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.BPlayDtl(null);
        }

    }
}