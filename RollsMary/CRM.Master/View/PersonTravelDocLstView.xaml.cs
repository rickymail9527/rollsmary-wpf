using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>

    public partial class PersonTravelDocLstView : BaseCore
    {
        public PersonTravelDocLstView()
        {
            this.DataContext = ViewModelLocator.PersonTravelDocLstViewMain(null);
            InitializeComponent();
        }

        public PersonTravelDocLstView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.PersonTravelDocLstViewMain(pKey);
            InitializeComponent();
        }


    }
}
