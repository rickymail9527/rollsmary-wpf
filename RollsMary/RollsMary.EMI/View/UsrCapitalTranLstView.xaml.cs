using RollsMary.Base.View;
using RollsMary.EMI.ViewModel;

namespace RollsMary.EMI.View {
    /// <summary>
    /// Description for ChipTranLstView.
    /// </summary>
    public partial class UsrCapitalTranLstView : BaseCore {

        public UsrCapitalTranLstView() {
            this.DataContext = ViewModelLocator.UsrCapitalTranLstView(null);
            InitializeComponent();
        }

        public UsrCapitalTranLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.UsrCapitalTranLstView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.UsrCapitalTranLstView(null);
        }
    }
}