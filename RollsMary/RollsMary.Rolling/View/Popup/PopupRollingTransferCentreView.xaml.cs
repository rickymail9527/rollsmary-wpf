
using RollsMary.Base.View;

namespace RollsMary.Rolling.View.Popup {
    /// <summary>
    /// Interaction logic for PopupRollingTransferCentreView.xaml
    /// </summary>
    public partial class PopupRollingTransferCentreView : BaseCore {
        public PopupRollingTransferCentreView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingTransferCentre(null);
            InitializeComponent();
        }

        public PopupRollingTransferCentreView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingTransferCentre(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupRollingTransferCentre(null);
        }
    }
}
