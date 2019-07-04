using RollsMary.Base.View;

namespace RollsMary.Poker.View {
    /// <summary>
    /// Description for PlaceRemarkView.
    /// </summary>
    public partial class PlaceRemarkView : BaseCore {

        public PlaceRemarkView() {
            this.DataContext = ViewModel.ViewModelLocator.PlaceRemarkViewModel(null);
            InitializeComponent();
        }

        public PlaceRemarkView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PlaceRemarkViewModel(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PlaceRemarkViewModel(null);
        }
    }
}
