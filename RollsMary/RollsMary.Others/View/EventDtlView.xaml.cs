using RollsMary.Base.View;

namespace RollsMary.Others.View {
    /// <summary>
    /// Interaction logic for EventDtlView.xaml
    /// </summary>
    public partial class EventDtlView : BaseCore {
        public EventDtlView() {
            this.DataContext = Others.ViewModel.ViewModelLocator.EventDtl(null);
            InitializeComponent();
        }
        public EventDtlView(string pKey = null) {
            this.DataContext = Others.ViewModel.ViewModelLocator.EventDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.EventDtl(null);
        }
    }
}
