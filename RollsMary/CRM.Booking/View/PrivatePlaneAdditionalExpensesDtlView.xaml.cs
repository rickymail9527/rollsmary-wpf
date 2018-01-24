using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for Hotel
    /// </summary>
    public partial class PrivatePlaneAdditionalExpensesDtlView : BaseCore {

        public PrivatePlaneAdditionalExpensesDtlView() {
            this.DataContext = ViewModelLocator.PrivatePlaneAdditionalExpensesDtlViewMain(null);
            InitializeComponent();
        }

        public PrivatePlaneAdditionalExpensesDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.PrivatePlaneAdditionalExpensesDtlViewMain(null);
            InitializeComponent();
        }
    }
}