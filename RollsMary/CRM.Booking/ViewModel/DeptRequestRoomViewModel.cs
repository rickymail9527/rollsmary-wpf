using CRM.Booking.Model;
using CRM.Booking.ViewModel.DeptRequestRoom;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Windows;

namespace CRM.Booking.ViewModels {
    public class DeptRequestRoomViewModel : MvvmObserver {
        private CalendarViewModel __calendarVM;
        public CalendarViewModel CalendarVM {
            get { return __calendarVM ?? (__calendarVM = new CalendarViewModel()); }
        }

        private RoomRequestSummaryViewModel __roomRequestSummaryVM;
        public RoomRequestSummaryViewModel RoomRequestSummaryVM {
            get { return __roomRequestSummaryVM ?? (__roomRequestSummaryVM = new RoomRequestSummaryViewModel()); }
        }

        private RoomRequestViewModel __roomRequestVM;
        public RoomRequestViewModel RoomRequestVM {
            get { return __roomRequestVM ?? (__roomRequestVM = new RoomRequestViewModel()); }
        }

        private ObservableCollection<DeptModel> __deptLst;
        public ObservableCollection<DeptModel> DeptLst {
            get {
                return __deptLst ?? (__deptLst = new ObservableCollection<DeptModel> {
                    new DeptModel { DeptCd = "MD", DeptName = Lang.txtMDDeptTitle },
                    new DeptModel { DeptCd = "CS", DeptName = Lang.txtCSDeptTitle }
                });
            }
        }

        private DeptModel __selectedDept;
        public DeptModel SelectedDept {
            get { return __selectedDept; }
            set { this.SetValue(ref __selectedDept, value); }
        }

        #region Events
        public void UpdateDataButton_Click(object sender, RoutedEventArgs e) {

        }
        #endregion
    }
}
