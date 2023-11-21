using RollsMary.Base.View;
using System;

namespace RollsMary.Agent.View.CRMDashboard {
    /// <summary>
    /// Interaction logic for CRMDashboardAgentPreferenceView.xaml
    /// </summary>
    public partial class CRMDashboardAgentCalendarView : BaseCore {
        public CRMDashboardAgentCalendarView() {
            InitializeComponent();
        }

        private void Calendar_SelectedDatesChanged(object sender, System.Windows.Controls.SelectionChangedEventArgs e) {

            if (sender != null && sender is System.Windows.Controls.Calendar) {
                Model.CalendarSelectedMessage _message = new Model.CalendarSelectedMessage() {
                    pDateTime = ((System.Windows.Controls.Calendar)sender).SelectedDate ?? DateTime.Now
                };
                GalaSoft.MvvmLight.Messaging.Messenger.Default.Send(_message);
            }

            this.ModalDialog.IsOpen = false;

        }

        private void DatePicker_SelectedDateChanged(object sender, System.Windows.Controls.SelectionChangedEventArgs e) {
            if (sender != null && sender is System.Windows.Controls.DatePicker && ((System.Windows.Controls.DatePicker)sender).SelectedDate != null) {
                DateTime? _dt = ((System.Windows.Controls.DatePicker)sender).SelectedDate;
                Model.MthCalendarSelectedMessage _message = new Model.MthCalendarSelectedMessage() {
                    pDateTime = _dt ?? DateTime.Now,
                    pIsCalendarFormat = _dt.Value.Day == 1 ? true : false
                };
                GalaSoft.MvvmLight.Messaging.Messenger.Default.Send(_message);
            }
        }

        private void Calendar_MouseLeave(object sender, System.Windows.RoutedEventArgs e) {
            this.ModalDialog.IsOpen = false;
        }
    }
}
