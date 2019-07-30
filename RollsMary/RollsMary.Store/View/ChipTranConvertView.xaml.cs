using RollsMary.Base.View;

namespace RollsMary.Store.View {
    /// <summary>
    /// Description for ChipTranConvertView.
    /// </summary>
    public partial class ChipTranConvertView : BaseCore {

        public ChipTranConvertView() {
            this.DataContext = Store.ViewModel.ViewModelLocator.ChipTranConvert(null);
            InitializeComponent();
        }

        public ChipTranConvertView(string pKey = null) {
            this.DataContext = Store.ViewModel.ViewModelLocator.ChipTranConvert(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ChipTranConvert(null);
        }
    }
}