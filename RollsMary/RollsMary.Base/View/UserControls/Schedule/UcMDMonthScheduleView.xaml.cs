using RollsMary.Base.ViewModel.UserControls;
using System;
using System.Windows.Controls;

namespace RollsMary.Base.View.UserControls {
    /// <summary>
    /// Interaction logic for UcMDMonthScheduleView.xaml
    /// </summary>
    public partial class UcMDMonthScheduleView : UserControl {
        public UcMDMonthScheduleView() {
            InitializeComponent();
        }
        private void scheduler_PopupMenuShowing(object sender, DevExpress.Xpf.Scheduler.SchedulerMenuEventArgs e) {
            //对日程的右键菜单进行修改
            DevExpress.Xpf.Scheduler.SchedulerControl control = schedulerControl1;
            if (e.Menu.Name == DevExpress.Xpf.Scheduler.UI.SchedulerMenuItemName.DefaultMenu) {
                for (int i = 0; i < e.Menu.Items.Count; i++) {
                    DevExpress.Xpf.Scheduler.Menu.SchedulerBarItem menuItem = e.Menu.Items[i] as DevExpress.Xpf.Scheduler.Menu.SchedulerBarItem;
                    if (menuItem != null) {
                        menuItem.IsVisible = false;
                    }

                }
            }
        }

        private void schedulerControl1_MouseLeftButtonDown(object sender, System.Windows.Input.MouseButtonEventArgs e) {
            var _vm = this.DataContext as UcMDMonthScheduleViewModel;
            if (_vm != null) {
                _vm.IsDateDicClear = false;
                _vm.SelectionColor = "#FFFFFF";

            }
        }

        private void schedulerControl1_MouseLeftButtonUp(object sender, System.Windows.Input.MouseButtonEventArgs e) {
            if (sender != null && sender is DevExpress.Xpf.Scheduler.SchedulerControl) {
                DevExpress.Xpf.Scheduler.SchedulerControl schl = (DevExpress.Xpf.Scheduler.SchedulerControl)sender;
                if (((DevExpress.Xpf.Scheduler.SchedulerControl)sender).SelectedInterval != null) {
                    DateTime _startDt = (((DevExpress.Xpf.Scheduler.SchedulerControl)sender).SelectedInterval).Start;
                    DateTime _endDt = (((DevExpress.Xpf.Scheduler.SchedulerControl)sender).SelectedInterval).End.AddDays(-1);
                    var _vm = this.DataContext as UcMDMonthScheduleViewModel;
                    if (_vm != null) {
                        if (_startDt.ToShortDateString() == _endDt.ToShortDateString()) {
                            _vm.LoadSelectionChanged(_startDt, Guid.NewGuid());
                        } else {
                            _vm.CancleMultiSelected();
                        }
                    }
                }
            }
        }
    }
}
