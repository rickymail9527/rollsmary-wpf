using RollsMary.Base.View;

namespace RollsMary.Operate.View.Popup {

    public partial class PopupLocationMovementView : BaseCore {

        public PopupLocationMovementView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupLocationMovement(null);
            InitializeComponent();
        }

        public PopupLocationMovementView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupLocationMovement(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupLocationMovement(null);
        }
    }
}
