using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for CustBlackListLstView.xaml
    /// </summary>
    public partial class CustBlackListLstView : BaseCore {

        public CustBlackListLstView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.CustBlackListLst(null);
            InitializeComponent();
        }

        public CustBlackListLstView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.CustBlackListLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CustBlackListLst(null);
        }
    }
}
