using RollsMary.Base.View;

namespace RollsMary.Foreign.View.Popup {
    /// <summary>
    /// Interaction logic for PopupForeignTranDtlView.xaml
    /// </summary>
    public partial class PopupForeignTranDtlView : BaseCore {
        public PopupForeignTranDtlView() {
            this.DataContext = Foreign.ViewModel.ViewModelLocator.PopupForeignTranDtl(null);
            InitializeComponent();
        }

        public PopupForeignTranDtlView(string pKey = null) {
            this.DataContext = Foreign.ViewModel.ViewModelLocator.PopupForeignTranDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupForeignTranDtl(null);
        }
    }
}
