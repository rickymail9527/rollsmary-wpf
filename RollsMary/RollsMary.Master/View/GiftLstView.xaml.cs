using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Description for CreditControlLst.
    /// </summary>
    public partial class GiftLstView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CreditControlLst class.
        /// </summary>
        public GiftLstView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.GiftLst(null);
            InitializeComponent();
        }

        public GiftLstView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.GiftLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.GiftLst(null);
        }
    }
}