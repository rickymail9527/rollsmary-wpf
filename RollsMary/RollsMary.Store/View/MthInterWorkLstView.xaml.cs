using RollsMary.Base.View;

namespace RollsMary.Store.View {
    /// <summary>
    /// Interaction logic for MthInterWorkLstView.xaml
    /// </summary>
    public partial class MthInterWorkLstView : BaseCore {
        public MthInterWorkLstView() {
            this.DataContext = Store.ViewModel.ViewModelLocator.MthInterWorkLst(null);
            InitializeComponent();
        }

        public MthInterWorkLstView(string pKey = null) {
            this.DataContext = Store.ViewModel.ViewModelLocator.MthInterWorkLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.MthInterWorkLst(null);
        }
    }
}
