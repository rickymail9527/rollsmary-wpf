using RollsMary.Base.View;


namespace RollsMary.Rolling.View.Popup {
    /// <summary>
    /// Interaction logic for PopupRequestRemark
    /// </summary>
    public partial class PopupRollingCentreTipsView : BaseCore {
        public PopupRollingCentreTipsView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingCentreTips(null);
            InitializeComponent();
        }

        public PopupRollingCentreTipsView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingCentreTips(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupRollingCentreTips(null);
        }
    }
}
