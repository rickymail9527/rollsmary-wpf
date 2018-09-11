using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class TravelAgencyDtlView : BaseCore
    {
        public TravelAgencyDtlView()
        {
            this.DataContext = ViewModelLocator.TravelAgencyDtlViewMain(null);
            InitializeComponent();
        }

        public TravelAgencyDtlView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.TravelAgencyDtlViewMain(pKey);
            InitializeComponent();
        }


    }



}
