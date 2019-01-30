using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class AirportDtlView : BaseCore
    {
        public AirportDtlView()
        {
            this.DataContext = ViewModelLocator.AirportDtlViewMain(null);
            InitializeComponent();
        }

        public AirportDtlView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.AirportDtlViewMain(pKey);
            InitializeComponent();
        }


    }



}
