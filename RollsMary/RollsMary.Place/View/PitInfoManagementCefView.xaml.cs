using RollsMary.Base.View;

namespace RollsMary.Place.View {

    /// <summary>
    /// Description for CurrencyRateLst.
    /// </summary>
    public partial class PitInfoManagementCefView : BaseCore {

        public PitInfoManagementCefView() {
            this.DataContext = ViewModel.ViewModelLocator.PitInfoManagementCef(null);
            InitializeComponent();
        }

        public PitInfoManagementCefView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PitInfoManagementCef(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            //Counter Rolling use single Instance
        }
    }
}