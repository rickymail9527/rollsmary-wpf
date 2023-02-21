using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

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