using RollsMary.Base.View;

namespace RollsMary.TeleBet.View.Popup {
    /// <summary>
    /// Interaction logic for PopupSCMv3TelebetTranPlayTypeInfoView.xaml
    /// </summary>
    public partial class PopupSCMv3TelebetTranPlayTypeInfoView : BaseCore {
        public PopupSCMv3TelebetTranPlayTypeInfoView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupSCMv3TelebetTranPlayTypeInfo(null);
            InitializeComponent();
        }

        public PopupSCMv3TelebetTranPlayTypeInfoView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupSCMv3TelebetTranPlayTypeInfo(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupSCMv3TelebetTranPlayTypeInfo(null);
        }
    }
}
