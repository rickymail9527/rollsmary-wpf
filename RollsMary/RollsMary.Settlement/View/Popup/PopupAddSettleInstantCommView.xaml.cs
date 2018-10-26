using RollsMary.Base.View;

namespace RollsMary.Settlement.View.Popup {
    /// <summary>
    /// Interaction logic for PopupAddInstantComm.xaml
    /// </summary>
    public partial class PopupAddSettleInstantCommView : BaseCore {
        public PopupAddSettleInstantCommView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupAddSettleInstantComm(null);
            InitializeComponent();
        }

        public PopupAddSettleInstantCommView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupAddSettleInstantComm(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupAddSettleInstantComm(null);
        }
    }
}
