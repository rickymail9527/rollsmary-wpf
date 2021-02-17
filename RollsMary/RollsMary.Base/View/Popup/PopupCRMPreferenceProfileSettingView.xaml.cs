using RollsMary.Base.View;

namespace RollsMary.Base.View.PopUp
{

    /// <summary>
    /// Description for PopupCRMPreferenceFormView.xaml.
    /// </summary>
    public partial class PopupCRMPreferenceProfileSettingView : BaseCore
    {
        public PopupCRMPreferenceProfileSettingView()
        {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupCRMPreferenceProfileSettingView(null);
            InitializeComponent();
        }

        public PopupCRMPreferenceProfileSettingView(string pKey = null)
        {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupCRMPreferenceProfileSettingView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel()
        {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupCRMPreferenceProfileSettingView(null);
        }
    }
}