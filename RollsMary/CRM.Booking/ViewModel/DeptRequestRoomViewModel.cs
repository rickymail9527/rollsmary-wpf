using CRM.Booking.Helper.OptionLst;
using CRM.Booking.ViewModel.DeptRequestRoom;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace CRM.Booking.ViewModels {
    public class DeptRequestRoomViewModel : MvvmObserver {
        private bool __showBusyCtrl;
        public bool ShowBusyCtrl {
            get { return __showBusyCtrl; }
            set {
                __showBusyCtrl = value;
                this.CalendarVM.CanShowBusyCtrl = !value;
                this.RoomRequestSummaryVM.CanShowBusyCtrl = !value;
                this.RoomRequestVM.CanShowBusyCtrl = !value;
            }
        }

        private CalendarViewModel __calendarVM;
        public CalendarViewModel CalendarVM {
            get {
                if (__calendarVM == null) {
                    __calendarVM = new CalendarViewModel();
                    __calendarVM.PropertyChanged += (sender, e) => {
                        switch (e.PropertyName) {
                            case nameof(__calendarVM.SelectedDate):
                                this.RoomRequestVM.SetCheckInDate(__calendarVM.SelectedDate ?? DateTime.Now);
                                this.RoomRequestSummaryVM.SetRequestDate(__calendarVM.SelectedDate ?? DateTime.Now);
                                break;
                            case nameof(__calendarVM.IsBusy):
                                this.SetIsBusy();
                                break;
                            default:
                                break;
                        }
                    };
                }

                return __calendarVM;
            }
        }

        private RoomRequestSummaryViewModel __roomRequestSummaryVM;
        public RoomRequestSummaryViewModel RoomRequestSummaryVM {
            get {
                if (__roomRequestSummaryVM == null) {
                    __roomRequestSummaryVM = new RoomRequestSummaryViewModel();
                    __roomRequestSummaryVM.PropertyChanged += (sender, e) => {
                        switch (e.PropertyName) {
                            case nameof(__roomRequestSummaryVM.SelectedHotel):
                                this.CalendarVM.SetRequestHotel(__roomRequestSummaryVM.SelectedHotel);
                                break;
                            case nameof(__roomRequestSummaryVM.SelectedRegion):
                                this.CalendarVM.SetHotelRegion(__roomRequestSummaryVM.SelectedRegion);
                                break;
                            case nameof(__roomRequestSummaryVM.IsBusy):
                                this.SetIsBusy();
                                break;
                            default:
                                break;
                        }
                    };
                }

                return __roomRequestSummaryVM;
            }
        }

        private RoomRequestViewModel __roomRequestVM;
        public RoomRequestViewModel RoomRequestVM {
            get {
                if (__roomRequestVM == null) {
                    __roomRequestVM = new RoomRequestViewModel();
                    __roomRequestVM.PropertyChanged += (sender, e) => {
                        switch (e.PropertyName) {
                            case nameof(__roomRequestVM.IsBusy):
                                this.SetIsBusy();
                                break;
                            case nameof(__roomRequestVM.SelectedDate):
                                var startDate = __roomRequestVM.SelectedDate;
                                this.CalendarVM.SetYearMonth(startDate.Year, startDate.Month, startDate);
                                break;
                            default:
                                break;
                        }
                    };
                }

                return __roomRequestVM;
            }
        }

        private ObservableCollection<Option> __deptLst;
        public ObservableCollection<Option> DeptLst {
            get {
                if (__deptLst == null) {
                    __deptLst = RequestRoomDeptLst.Get();
                }

                return __deptLst;
            }
        }

        private Option __selectedDept;
        public Option SelectedDept {
            get { return __selectedDept; }
            set {
                if (this.SetValue(ref __selectedDept, value)) {
                    this.CalendarVM.SetRequestDepartment(value?.Key);
                    this.RoomRequestVM.SetDepartment(value?.Key);
                    this.RoomRequestSummaryVM.SetRequestDepartment(value?.Key);
                }
            }
        }

        public DeptRequestRoomViewModel() {
            this.ShowBusyCtrl = true;
            this.IsBusy = true;

            this.SelectedDept = this.DeptLst.FirstOrDefault(item => item.Key == LoginInfo.wDept?.ToUpper()) ?? this.DeptLst.First();
        }

        #region Events
        public void RefreshDataButton_Click(object sender, RoutedEventArgs e) {
            this.ShowBusyCtrl = true;
            this.IsBusy = true;

            this.CalendarVM.LoadData();
            this.RoomRequestSummaryVM.LoadData();
            this.RoomRequestVM.LoadData();
        }

        private void SetIsBusy() {
            if (this.ShowBusyCtrl) {
                this.IsBusy = CalendarVM.IsBusy || RoomRequestSummaryVM.IsBusy || RoomRequestVM.IsBusy;
                this.ShowBusyCtrl = this.IsBusy;
            }
        }
        #endregion
    }
}
