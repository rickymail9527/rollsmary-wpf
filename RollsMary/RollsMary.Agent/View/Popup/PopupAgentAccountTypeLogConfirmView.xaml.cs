using RollsMary.Base.View;
namespace RollsMary.Agent.View.Popup {
    /// <summary>
    /// Interaction logic for PopupAgentAccountTypeLogConfirmViewModel.xaml
    /// </summary>
    public partial class PopupAgentAccountTypeLogConfirmView : BaseCore {
        public PopupAgentAccountTypeLogConfirmView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentAccountTypeLogConfirm(null);
            InitializeComponent();
        }

        public PopupAgentAccountTypeLogConfirmView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentAccountTypeLogConfirm(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentAccountTypeLogConfirm(null);
        }
    }
}
