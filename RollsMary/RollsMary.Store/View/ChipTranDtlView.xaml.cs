using RollsMary.Base.View;

namespace RollsMary.Store.View {

    /// <summary>
    /// Description for PopupActionBy.
    /// </summary>
    public partial class ChipTranDtlView : BaseCore {

        public ChipTranDtlView() {
            this.DataContext = Store.ViewModel.ViewModelLocator.ChipTranDtl(null);
            InitializeComponent();
        }

        public ChipTranDtlView(string pKey = null) {
            this.DataContext = Store.ViewModel.ViewModelLocator.ChipTranDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ChipTranDtl(null);
        }
    }
}