using RollsMary.Base.View;

namespace RollsMary.BPlay.View {
    /// <summary>
    /// Description for CreditControlLst.
    /// </summary>
    public partial class BPlayLstView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CreditControlLst class.
        /// </summary>
        public BPlayLstView() {
            this.DataContext = BPlay.ViewModel.ViewModelLocator.BPlayLst(null);
            InitializeComponent();
        }
        public BPlayLstView(string pKey = null) {
            this.DataContext = BPlay.ViewModel.ViewModelLocator.BPlayLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = BPlay.ViewModel.ViewModelLocator.BPlayLst(null);
        }

    }
}