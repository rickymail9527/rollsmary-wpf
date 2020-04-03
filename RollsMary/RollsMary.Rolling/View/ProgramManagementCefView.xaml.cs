using RollsMary.Base.View;

namespace RollsMary.Rolling.View {

    /// <summary>
    /// Description for CurrencyRateLst.
    /// </summary>
    public partial class ProgramManagementCefView : BaseCore {

        public ProgramManagementCefView() {
            this.DataContext = ViewModel.ViewModelLocator.ProgramManagementCef(null);
            InitializeComponent();
        }

        public ProgramManagementCefView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.ProgramManagementCef(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            //Counter Rolling use single Instance
        }
    }
}