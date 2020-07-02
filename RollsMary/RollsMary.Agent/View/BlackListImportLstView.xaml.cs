
using RollsMary.Base.View;

namespace RollsMary.Agent.View {

    public partial class BlackListImportLstView : BaseCore {
        public BlackListImportLstView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.BlackListImportLst(null);
            InitializeComponent();
        }

        public BlackListImportLstView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.BlackListImportLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Agent.ViewModel.ViewModelLocator.BlackListImportLst(null);
        }
    }
}

