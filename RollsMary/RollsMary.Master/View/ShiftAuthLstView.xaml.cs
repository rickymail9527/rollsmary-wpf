using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Description for ChipTranLstView.
    /// </summary>
    public partial class ShiftAuthLstView : BaseCore {

        public ShiftAuthLstView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.ShiftAuthLst(null);
            InitializeComponent();
        }

        public ShiftAuthLstView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.ShiftAuthLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ShiftAuthLst(null);
        }

    }
}