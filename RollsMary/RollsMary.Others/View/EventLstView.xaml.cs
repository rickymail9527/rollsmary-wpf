using RollsMary.Base.View;

namespace RollsMary.Others.View {
    /// <summary>
    /// Interaction logic for EventLstView.xaml
    /// </summary>
    public partial class EventLstView : BaseCore {
        public EventLstView() {
            this.DataContext = Others.ViewModel.ViewModelLocator.EventLst(null);
            InitializeComponent();
        }

        public EventLstView(string pKey = null) {
            this.DataContext = Others.ViewModel.ViewModelLocator.EventLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.EventLst(null);
        }
    }
}
