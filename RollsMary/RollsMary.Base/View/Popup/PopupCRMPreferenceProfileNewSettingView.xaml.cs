using RollsMary.Base.View;

namespace RollsMary.Base.View.PopUp
{

    /// <summary>
    /// Description for PopupCRMPreferenceFormView.xaml.
    /// </summary>
    public partial class PopupCRMPreferenceProfileNewSettingView : BaseCore
    {
        public PopupCRMPreferenceProfileNewSettingView()
        {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupCRMPreferenceProfileNewSettingView(null);
            InitializeComponent();
        }

        public PopupCRMPreferenceProfileNewSettingView(string pKey = null)
        {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupCRMPreferenceProfileNewSettingView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel()
        {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupCRMPreferenceProfileNewSettingView(null);
        }
    }
}