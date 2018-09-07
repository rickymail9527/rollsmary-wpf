using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class PersonTravelDocDtlView : BaseCore {
        public PersonTravelDocDtlView() {
            this.DataContext = ViewModelLocator.PersonTravelDocDtlViewMain(null);
            InitializeComponent();
        }

        public PersonTravelDocDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.PersonTravelDocDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}
