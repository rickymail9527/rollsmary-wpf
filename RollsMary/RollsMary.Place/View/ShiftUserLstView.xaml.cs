using RollsMary.Base.View;

namespace RollsMary.Place.View {
    /// <summary>
    /// Description for ChipTranLstView.
    /// </summary>
    public partial class ShiftUserLstView : BaseCore {

        public ShiftUserLstView() {
            this.DataContext = Place.ViewModel.ViewModelLocator.ShiftUserLst(null);
            InitializeComponent();
        }

        public ShiftUserLstView(string pKey = null) {
            this.DataContext = Place.ViewModel.ViewModelLocator.ShiftUserLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ShiftUserLst(null);
        }

    }
}