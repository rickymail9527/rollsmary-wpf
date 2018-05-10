using RollsMary.Base.View;

namespace RollsMary.Operate.View.Popup {
    /// <summary>
    /// Interaction logic for PopupOpSmsDemoView.xaml
    /// </summary>
    public partial class PopupOpSmsDemoView : BaseCore {
        public PopupOpSmsDemoView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupOpSmsDemo(null);
            InitializeComponent();
        }

        public PopupOpSmsDemoView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupOpSmsDemo(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupOpSmsDemo(null);
        }
    }
}
