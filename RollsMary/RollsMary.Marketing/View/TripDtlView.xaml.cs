using RollsMary.Base.View;
using System;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Interaction logic for TripDtlView.xaml
    /// </summary>
    public partial class TripDtlView : BaseCore {
        public TripDtlView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.TripDtlView(null);
            InitializeComponent();
            monthScheduler.OptionsCustomization.AllowAppointmentCreate = DevExpress.XtraScheduler.UsedAppointmentType.None;
            monthScheduler.OptionsCustomization.AllowAppointmentEdit = DevExpress.XtraScheduler.UsedAppointmentType.None;
            monthScheduler.OptionsCustomization.AllowAppointmentDrag = DevExpress.XtraScheduler.UsedAppointmentType.None;
            monthScheduler.OptionsCustomization.AllowAppointmentDelete = DevExpress.XtraScheduler.UsedAppointmentType.None;

            dayscheduler.OptionsCustomization.AllowAppointmentCreate = DevExpress.XtraScheduler.UsedAppointmentType.None;
            dayscheduler.OptionsCustomization.AllowAppointmentEdit = DevExpress.XtraScheduler.UsedAppointmentType.None;
            dayscheduler.OptionsCustomization.AllowAppointmentDrag = DevExpress.XtraScheduler.UsedAppointmentType.None;
            dayscheduler.OptionsCustomization.AllowAppointmentDelete = DevExpress.XtraScheduler.UsedAppointmentType.None;

            fullWeekScheduler.OptionsCustomization.AllowAppointmentCreate = DevExpress.XtraScheduler.UsedAppointmentType.None;
            fullWeekScheduler.OptionsCustomization.AllowAppointmentEdit = DevExpress.XtraScheduler.UsedAppointmentType.None;
            fullWeekScheduler.OptionsCustomization.AllowAppointmentDrag = DevExpress.XtraScheduler.UsedAppointmentType.None;
            fullWeekScheduler.OptionsCustomization.AllowAppointmentDelete = DevExpress.XtraScheduler.UsedAppointmentType.None;
        }
        public TripDtlView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.TripDtlView(pKey);
            InitializeComponent();
            monthScheduler.OptionsCustomization.AllowAppointmentCreate = DevExpress.XtraScheduler.UsedAppointmentType.None;
            monthScheduler.OptionsCustomization.AllowAppointmentEdit = DevExpress.XtraScheduler.UsedAppointmentType.None;
            monthScheduler.OptionsCustomization.AllowAppointmentDrag = DevExpress.XtraScheduler.UsedAppointmentType.None;
            monthScheduler.OptionsCustomization.AllowAppointmentDelete = DevExpress.XtraScheduler.UsedAppointmentType.None;

            dayscheduler.OptionsCustomization.AllowAppointmentCreate = DevExpress.XtraScheduler.UsedAppointmentType.None;
            dayscheduler.OptionsCustomization.AllowAppointmentEdit = DevExpress.XtraScheduler.UsedAppointmentType.None;
            dayscheduler.OptionsCustomization.AllowAppointmentDrag = DevExpress.XtraScheduler.UsedAppointmentType.None;
            dayscheduler.OptionsCustomization.AllowAppointmentDelete = DevExpress.XtraScheduler.UsedAppointmentType.None;

            fullWeekScheduler.OptionsCustomization.AllowAppointmentCreate = DevExpress.XtraScheduler.UsedAppointmentType.None;
            fullWeekScheduler.OptionsCustomization.AllowAppointmentEdit = DevExpress.XtraScheduler.UsedAppointmentType.None;
            fullWeekScheduler.OptionsCustomization.AllowAppointmentDrag = DevExpress.XtraScheduler.UsedAppointmentType.None;
            fullWeekScheduler.OptionsCustomization.AllowAppointmentDelete = DevExpress.XtraScheduler.UsedAppointmentType.None;
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.TripDtlView(null);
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

        private void scheduler_SelectionChanged(object sender, System.EventArgs e) {
            if (sender != null && sender is DevExpress.Xpf.Scheduler.SchedulerControl) {
                if (((DevExpress.Xpf.Scheduler.SchedulerControl)sender).SelectedInterval != null) {
                    DateTime dt = ((DevExpress.Xpf.Scheduler.SchedulerControl)sender).SelectedInterval.Start;
                    Base.Model.MthSchedulerStartTimeChangedMessage _message = new Base.Model.MthSchedulerStartTimeChangedMessage() { pStartTime = dt };
                    GalaSoft.MvvmLight.Messaging.Messenger.Default.Send(_message);
                }
            }
        }

        private void Calendar_MouseLeave(object sender, System.Windows.RoutedEventArgs e) {
            this.ModalDialog.IsOpen = false;
        }

        private void Calendar_MouseLeave(object sender, System.Windows.Input.MouseEventArgs e) {

        }


    }
}
