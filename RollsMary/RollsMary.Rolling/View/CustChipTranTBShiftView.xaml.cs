using RollsMary.Base.View;

namespace RollsMary.Rolling.View {
    /// <summary>
    /// Interaction logic for CustChipTranTBShiftView.xaml
    /// </summary>
    public partial class CustChipTranTBShiftView : BaseCore {
        public CustChipTranTBShiftView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.CustChipTranTBShift(null);
            InitializeComponent();
        }

        public CustChipTranTBShiftView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.CustChipTranTBShift(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CustChipTranTBShift(null);
        }
    }
}
