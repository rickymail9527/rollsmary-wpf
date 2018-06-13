using CRM.Master.ViewModel;
using RollsMary.Base.View;


namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for SpaSettingsLstView.xaml
    /// </summary>
    public partial class SpaSettingsLstView : BaseCore
    {
        public SpaSettingsLstView()
        {
            this.DataContext = ViewModelLocator.SpaSettingsLstViewModelMain(null);
            InitializeComponent();
        }


        public SpaSettingsLstView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.SpaSettingsLstViewModelMain(pKey);
            InitializeComponent();
        }


    }
}
