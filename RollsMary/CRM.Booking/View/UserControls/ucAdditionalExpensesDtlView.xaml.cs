using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View.UserControls {

    /// <summary>
    /// Interaction logic for ucAdditionalExpensesDtlView.xaml
    /// </summary>
    public partial class ucAdditionalExpensesDtlView : BaseCore {

        public ucAdditionalExpensesDtlView() {
            this.DataContext = ViewModelLocator.ucAdditionalExpensesDtlViewMain(null);
            InitializeComponent();
        }

        public ucAdditionalExpensesDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.ucAdditionalExpensesDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}