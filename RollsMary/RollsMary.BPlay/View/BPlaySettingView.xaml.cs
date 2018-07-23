using RollsMary.Base.View;

namespace RollsMary.BPlay.View {
    /// <summary>
    /// Description for CreditControlLst.
    /// </summary>
    public partial class BPlaySettingView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CreditControlLst class.
        /// </summary>
        public BPlaySettingView() {
            this.DataContext = BPlay.ViewModel.ViewModelLocator.BPlaySetting(null);
            InitializeComponent();
        }

        public BPlaySettingView(string pKey = null) {
            this.DataContext = BPlay.ViewModel.ViewModelLocator.BPlaySetting(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.BPlaySetting(null);
        }
    }
}