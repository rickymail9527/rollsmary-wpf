using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// 戶口資料 > 戶口備註管理
    /// Interaction logic for AgentRemarkHisLst.xaml
    /// </summary>
    public partial class AgentRemarkHisLstView : BaseCore {
        public AgentRemarkHisLstView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentRemarkHisLst(null);
            InitializeComponent();
        }

        public AgentRemarkHisLstView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentRemarkHisLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentRemarkHisLst(null);
        }
    }
}
