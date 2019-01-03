using RollsMary.Agent.ViewModel;
using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class RoveLstView : BaseCore {
        public RoveLstView() {
            this.DataContext = ViewModelLocator.RoveLstViewMain(null);
            InitializeComponent();
        }

        public RoveLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.RoveLstViewMain(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RoveLstViewMain(null);
        }
    }


}
