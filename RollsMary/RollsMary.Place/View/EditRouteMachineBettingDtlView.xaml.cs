using RollsMary.Base.View;

namespace RollsMary.Place.View {
    /// <summary>
    /// Interaction logic for EditRouteMachineBettingDtlView.xaml
    /// </summary>
    public partial class EditRouteMachineBettingDtlView : BaseCore {
        public EditRouteMachineBettingDtlView() {
            this.DataContext = Place.ViewModel.ViewModelLocator.EditRouteMachineBettingDtl(null);
            InitializeComponent();
        }

        public EditRouteMachineBettingDtlView(string pKey = null) {
            this.DataContext = Place.ViewModel.ViewModelLocator.EditRouteMachineBettingDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.EditRouteMachineBettingDtl(null);
        }
    }
}
