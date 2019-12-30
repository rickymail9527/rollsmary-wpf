using RollsMary.Base.View;

namespace RollsMary.TeleBet.View.Popup {
    /// <summary>
    /// Interaction logic for PopupSCMv3TelebetTranCheckOutView.xaml
    /// </summary>
    public partial class PopupSCMv3TelebetTranCheckOutView : BaseCore {
        public PopupSCMv3TelebetTranCheckOutView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupSCMv3TelebetTranCheckOut(null);
            InitializeComponent();
        }

        public PopupSCMv3TelebetTranCheckOutView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupSCMv3TelebetTranCheckOut(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupSCMv3TelebetTranCheckOut(null);
        }
    }
}
