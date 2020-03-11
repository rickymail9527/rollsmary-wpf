using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for BlackListLstView.xaml
    /// </summary>
    public partial class BlackListLstView : BaseCore {

        public BlackListLstView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.BlackListLst(null);
            InitializeComponent();
        }

        public BlackListLstView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.BlackListLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.BlackListLst(null);
        }
    }
}
