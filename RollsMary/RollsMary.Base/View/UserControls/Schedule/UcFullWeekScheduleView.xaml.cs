
using DevExpress.XtraScheduler;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using System;

namespace RollsMary.Base.View.UserControls {

    /// <summary>
    /// Interaction logic for UcFullWeekSchedule.xaml
    /// </summary>
    public partial class UcFullWeekScheduleView : BaseCore {

        public UcFullWeekScheduleView() {
            InitializeComponent();
            scheduler.OptionsCustomization.AllowAppointmentCreate = DevExpress.XtraScheduler.UsedAppointmentType.None;
            scheduler.OptionsCustomization.AllowAppointmentEdit = DevExpress.XtraScheduler.UsedAppointmentType.None;
            scheduler.OptionsCustomization.AllowAppointmentDrag = DevExpress.XtraScheduler.UsedAppointmentType.None;
            scheduler.OptionsCustomization.AllowAppointmentDelete = DevExpress.XtraScheduler.UsedAppointmentType.None;
            //  DevExpress.Xpf.Core.ThemeManager.ApplicationThemeName = DevExpress.Xpf.Core.Theme.Office2010BlueName;
        }

        private void scheduler_MouseDoubleClick(object sender, System.Windows.Input.MouseButtonEventArgs e) {
            if (sender != null && sender is DevExpress.Xpf.Scheduler.SchedulerControl) {
                GetCalendarInfoListResult _model = new GetCalendarInfoListResult();
                string _actionType = "I";
                if (((DevExpress.Xpf.Scheduler.SchedulerControl)sender).SelectedAppointments != null && ((DevExpress.Xpf.Scheduler.SchedulerControl)sender).SelectedAppointments.Count > 0) {
                    Appointment _a = (((DevExpress.Xpf.Scheduler.SchedulerControl)sender).SelectedAppointments)[0];
                    _model = new GetCalendarInfoListResult() {
                        AllDay = _a.AllDay,
                        RowID = (long)_a.Id,
                        wTitle = _a.Subject,
                        wRemark = _a.Description,
                        wStartTime = _a.Start,
                        wEndTime = _a.End,
                        wLocation = _a.Location
                    };
                    _actionType = "U";
                    WeekSchedulerDblClickSelectedMessage _message = new WeekSchedulerDblClickSelectedMessage() { model = _model, pActionType = _actionType };
                    GalaSoft.MvvmLight.Messaging.Messenger.Default.Send(_message);
                } else if (((DevExpress.Xpf.Scheduler.SchedulerControl)sender).SelectedInterval != null) {
                    DateTime dt = ((DevExpress.Xpf.Scheduler.SchedulerControl)sender).SelectedInterval.Start;
                    _model.wStartTime = dt;
                    WeekSchedulerDblClickSelectedMessage _message = new WeekSchedulerDblClickSelectedMessage() { model = _model, pActionType = _actionType };
                    GalaSoft.MvvmLight.Messaging.Messenger.Default.Send(_message);
                }
            }

        }

        private void scheduler_SelectionChanged(object sender, System.EventArgs e) {
            if (sender != null && sender is DevExpress.Xpf.Scheduler.SchedulerControl) {
                if (((DevExpress.Xpf.Scheduler.SchedulerControl)sender).SelectedInterval != null) {
                    DateTime dt = ((DevExpress.Xpf.Scheduler.SchedulerControl)sender).SelectedInterval.Start;
                    WeekSchedulerSelectionChangedMessage _message = new WeekSchedulerSelectionChangedMessage() { wStartDate = dt };
                    GalaSoft.MvvmLight.Messaging.Messenger.Default.Send(_message);
                }
            }

            //if (sender != null && sender is DevExpress.Xpf.Scheduler.SchedulerControl) {
            //    if (((DevExpress.Xpf.Scheduler.SchedulerControl)sender).SelectedAppointments != null) {
            //        GetCalendarInfoListResult _model = new GetCalendarInfoListResult();
            //        if (((DevExpress.Xpf.Scheduler.SchedulerControl)sender).SelectedAppointments.Count > 0) {
            //            Appointment _a = (((DevExpress.Xpf.Scheduler.SchedulerControl)sender).SelectedAppointments)[0];
            //            _model = new GetCalendarInfoListResult() {
            //                AllDay = _a.AllDay,
            //                wRemark = _a.Description,
            //                wStartTime = _a.Start,
            //                wEndTime = _a.End,
            //                wLocation = _a.Location
            //            };
            //        }
            //        WeekSchedulerSelectionChangedMessage _message = new WeekSchedulerSelectionChangedMessage() { model = _model };
            //        GalaSoft.MvvmLight.Messaging.Messenger.Default.Send(_message);


            //    }
            //}
        }

        private void scheduler_PopupMenuShowing(object sender, DevExpress.Xpf.Scheduler.SchedulerMenuEventArgs e) {
            //对日程的右键菜单进行修改
            DevExpress.Xpf.Scheduler.SchedulerControl control = scheduler;
            if (e.Menu.Name == DevExpress.Xpf.Scheduler.UI.SchedulerMenuItemName.DefaultMenu) {
                for (int i = 0; i < e.Menu.Items.Count; i++) {
                    DevExpress.Xpf.Scheduler.Menu.SchedulerBarItem menuItem = e.Menu.Items[i] as DevExpress.Xpf.Scheduler.Menu.SchedulerBarItem;
                    if (menuItem != null) {
                        menuItem.IsVisible = false;
                    }

                }
            }
        }


    }
}