using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for SpaSettingsDtlView.xaml
    /// </summary>
    public partial class SpaSettingsDtlView : BaseCore
    {
        public SpaSettingsDtlView()
        {


            this.DataContext = ViewModelLocator.SpaSettingsDtlViewModelMain(null);
            InitializeComponent();
        }

        public SpaSettingsDtlView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.SpaSettingsDtlViewModelMain(pKey);
            InitializeComponent();
        }




    }
}
