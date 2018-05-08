using CRM.Booking.Helper.OptionLst;
using CRM.Booking.ViewModel.DeptRequestRoom;
using GalaSoft.MvvmLight.Messaging;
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
                            case nameof(__roomRequestSummaryVM.SelectedRegion):
                                this.CalendarVM.SetHotelRegion(__roomRequestSummaryVM.SelectedRegion);
                                break;
                            case nameof(__roomRequestSummaryVM.SelectedHotelType):
                                this.CalendarVM.SetHotelType(__roomRequestSummaryVM.SelectedHotelType);
                                break;
                            case nameof(__roomRequestSummaryVM.SelectedHotel):
                                this.CalendarVM.SetRequestHotelRoom(__roomRequestSummaryVM.SelectedHotel, null);
                                break;
                            case nameof(__roomRequestSummaryVM.SelectedRoomReqSummary):
                                var hotel = new Option { KeyID = __roomRequestSummaryVM.SelectedRoomReqSummary?.HotelRid, Title = __roomRequestSummaryVM.SelectedRoomReqSummary?.HotelName };
                                var room = new Option { KeyID = __roomRequestSummaryVM.SelectedRoomReqSummary?.RoomRid, Title = __roomRequestSummaryVM.SelectedRoomReqSummary?.RoomName };
                                this.CalendarVM.SetRequestHotelRoom(hotel, __roomRequestSummaryVM.SelectedRoomReqSummary?.RoomRid > 0 ? room : null);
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
                            case nameof(__roomRequestVM.SelectedEventRid):
                                var _eventRid = __roomRequestVM.SelectedEventRid;
                                this.CalendarVM.SetEvent(_eventRid);
                                this.RoomRequestSummaryVM.SetEvent(_eventRid);
                                break;
                            case nameof(__roomRequestVM.SelectedDate):
                                var _startDate = __roomRequestVM.SelectedDate;
                                this.CalendarVM.SetYearMonth(_startDate.Year, _startDate.Month, _startDate);
                                this.RoomRequestSummaryVM.SetRequestDate(_startDate);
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

            Messenger.Default.Unregister<string>(typeof(RoomRequestViewModel));
            Messenger.Default.Unregister<string>(typeof(RoomResponseViewModel));
            Messenger.Default.Register<string>(typeof(RoomRequestViewModel), typeof(RoomRequestViewModel), this.RecievedDeptRoomMessage);
            Messenger.Default.Register<string>(typeof(RoomResponseViewModel), typeof(RoomResponseViewModel), this.RecievedDeptRoomMessage);
        }

        #region Events
        public void RefreshDataButton_Click(object sender, RoutedEventArgs e) {
            this.ShowBusyCtrl = true;
            this.IsBusy = true;

            this.CalendarVM.LoadData();
            this.RoomRequestSummaryVM.LoadData();
            this.RoomRequestVM.LoadData();
        }
        #endregion

        private void SetIsBusy() {
            if (this.ShowBusyCtrl) {
                this.IsBusy = CalendarVM.IsBusy || RoomRequestSummaryVM.IsBusy || RoomRequestVM.IsBusy;
                this.ShowBusyCtrl = this.IsBusy;
            }
        }

        private void RecievedDeptRoomMessage(string message) {
            switch (message) {
                case "Saved_Command":
                    this.CalendarVM.LoadData();
                    this.RoomRequestSummaryVM.LoadData();
                    break;
                default:
                    break;
            }
        }
    }
}
