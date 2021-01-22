using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// 戶口資料 > 開戶格仔表
    /// Interaction logic for NewAgentCodeLst.xaml
    /// </summary>
    public partial class NewAgentCodeLstView : BaseCore {
        public NewAgentCodeLstView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.NewAgentCodeLst(null);
            InitializeComponent();
        }

        public NewAgentCodeLstView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.NewAgentCodeLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.NewAgentCodeLst(null);
        }
    }
}
