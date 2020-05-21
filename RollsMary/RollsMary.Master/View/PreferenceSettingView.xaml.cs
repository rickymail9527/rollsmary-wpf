using RollsMary.Base.View;

namespace RollsMary.Master.View
{

    /// <summary>
    /// Description for CurrencyRateLst.
    /// </summary>
    public partial class PreferenceSettingView : BaseCore
    {

        public PreferenceSettingView()
        {
            this.DataContext = ViewModel.ViewModelLocator.PreferenceSetting(null);
            InitializeComponent();
        }

        public PreferenceSettingView(string pKey = null)
        {
            this.DataContext = ViewModel.ViewModelLocator.PreferenceSetting(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel()
        {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PreferenceSetting(null);
        }
    }
}