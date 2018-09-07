using RollsMary.Base.View;

namespace RollsMary.Operate.View.Popup {
    /// <summary>
    /// Interaction logic for PopupChangeLocationView.xaml
    /// </summary>
    public partial class PopupChangeLocationView : BaseCore {

        public PopupChangeLocationView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupChangeLocation(null);
            InitializeComponent();
        }

        public PopupChangeLocationView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupChangeLocation(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupChangeLocation(null);
        }
    }
}
