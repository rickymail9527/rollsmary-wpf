using RollsMary.Base.View;

namespace RollsMary.Place.View {

    /// <summary>
    /// Description for PlaceShiftCutView.
    /// </summary>
    public partial class PlaceShiftCutView : BaseCore {

        public PlaceShiftCutView() {
            this.DataContext = ViewModel.ViewModelLocator.PlaceShiftCut(null);
            InitializeComponent();
        }

        public PlaceShiftCutView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PlaceShiftCut(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PlaceShiftCut(null);
        }
    }
}