using CRM.Booking.ViewModel;
using RollsMary.Base.View;
using System.Text.RegularExpressions;
using System.Windows.Input;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for BookingCheckInPrivatePlaneDtlView.xaml
    /// </summary>
    public partial class BookingCheckInDtlView : BaseCore {

        public BookingCheckInDtlView() {
            this.DataContext = ViewModelLocator.BookingCheckInDtlViewMain(null);
            InitializeComponent();
        }

        public BookingCheckInDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.BookingCheckInDtlViewMain(null);
            InitializeComponent();
        }

        private void NumberValidationTextBox(object sender, TextCompositionEventArgs e) {
            Regex regex = new Regex("[^0-9]+");
            e.Handled = regex.IsMatch(e.Text);
        }
    }
}