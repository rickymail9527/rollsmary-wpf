using CRM.Booking.Model;
using CRM.Booking.ViewModel.DeptRequestRoom;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Resources;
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
                            default:
                                break;
                        }
                    };
                }

                return __roomRequestVM;
            }
        }

        private ObservableCollection<DeptModel> __deptLst;
        public ObservableCollection<DeptModel> DeptLst {
            get {
                if (__deptLst == null) {
                    __deptLst = new ObservableCollection<DeptModel> {
                        new DeptModel { DeptCd = "DEVELOP", DeptName = Lang.txtMDDeptTitle },
                        new DeptModel { DeptCd = "ROOM", DeptName = Lang.txtCSDeptTitle }
                    };

                    this.SelectedDept = __deptLst.FirstOrDefault(item => item.DeptCd == LoginInfo.wDept?.ToUpper()) ?? __deptLst.First();
                }

                return __deptLst;
            }
        }

        private DeptModel __selectedDept;
        public DeptModel SelectedDept {
            get { return __selectedDept; }
            set {
                if (this.SetValue(ref __selectedDept, value)) {
                    this.CalendarVM.SetRequestDepartment(value?.DeptCd);
                    this.RoomRequestVM.SetDepartment(value?.DeptCd);
                    this.RoomRequestSummaryVM.SetRequestDepartment(value?.DeptCd);
                }
            }
        }

        public DeptRequestRoomViewModel() {
            this.ShowBusyCtrl = true;
            this.IsBusy = true;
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
