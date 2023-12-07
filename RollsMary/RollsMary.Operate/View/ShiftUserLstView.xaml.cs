using RollsMary.Base.View;

namespace RollsMary.Operate.View {
    /// <summary>
    /// Description for ChipTranLstView.
    /// </summary>
    public partial class ShiftUserLstView : BaseCore {

        public ShiftUserLstView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.ShiftUserLst(null);
            InitializeComponent();
        }

        public ShiftUserLstView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.ShiftUserLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ShiftUserLst(null);
        }
    }
}