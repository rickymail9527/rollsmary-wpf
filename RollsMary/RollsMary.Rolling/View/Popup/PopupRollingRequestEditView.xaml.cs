
using RollsMary.Base.View;

namespace RollsMary.Rolling.View.Popup {
    /// <summary>
    /// Interaction logic for PopupRollingTransferCentreView.xaml
    /// </summary>
    public partial class PopupRollingRequestEditView : BaseCore {
        public PopupRollingRequestEditView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingRequestEdit(null);
            InitializeComponent();
        }

        public PopupRollingRequestEditView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingRequestEdit(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupRollingRequestEdit(null);
        }
    }
}
