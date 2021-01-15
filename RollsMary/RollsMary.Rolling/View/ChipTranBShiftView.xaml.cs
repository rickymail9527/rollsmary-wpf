using RollsMary.Base.View;

namespace RollsMary.Rolling.View {
    /// <summary>
    /// Interaction logic for ChipTranBShiftView.xaml
    /// </summary>
    public partial class ChipTranBShiftView : BaseCore {
        public ChipTranBShiftView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.ChipTranBShift(null);
            InitializeComponent();
        }

        public ChipTranBShiftView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.ChipTranBShift(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ChipTranBShift(null);
        }
    }
}
