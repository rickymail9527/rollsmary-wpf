
using RollsMary.Base.View;

namespace RollsMary.Agent.View {

    public partial class BlackListImportDtlView : BaseCore {
        public BlackListImportDtlView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.BlackListImportDtl(null);
            InitializeComponent();
        }

        public BlackListImportDtlView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.BlackListImportDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Agent.ViewModel.ViewModelLocator.BlackListImportDtl(null);
        }
    }
}

