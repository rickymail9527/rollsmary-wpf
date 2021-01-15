using RollsMary.Base.View;

namespace RollsMary.Place.View {
    /// <summary>
    /// Interaction logic for EditRouteMachineBettingView.xaml
    /// </summary>
    public partial class EditRouteMachineBettingView : BaseCore {
        public EditRouteMachineBettingView() {
            this.DataContext = Place.ViewModel.ViewModelLocator.EditRouteMachineBetting(null);
            InitializeComponent();
        }

        public EditRouteMachineBettingView(string pKey = null) {
            this.DataContext = Place.ViewModel.ViewModelLocator.EditRouteMachineBetting(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.EditRouteMachineBetting(null);
        }
    }
}
