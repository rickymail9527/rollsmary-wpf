using RollsMary.Base.View;

namespace RollsMary.Agent.Popup.View {
    /// <summary>
    /// Interaction logic for PopupByCageItem.xaml
    /// </summary>
    public partial class PopupByCageItemView : BaseCore {
        public PopupByCageItemView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.PopupByCageItem(null);
            InitializeComponent();
        }

        public PopupByCageItemView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.PopupByCageItem(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupByCageItem(null);
        }
    }
}
