using RollsMary.Base.View;

namespace RollsMary.Place.View {

    /// <summary>
    /// Description for CurrencyRateLst.
    /// </summary>
    public partial class PitCefView : BaseCore {

        public PitCefView() {
            this.DataContext = ViewModel.ViewModelLocator.PitCef(null);
            InitializeComponent();
        }

        public PitCefView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PitCef(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            //Counter Rolling use single Instance
        }
    }
}