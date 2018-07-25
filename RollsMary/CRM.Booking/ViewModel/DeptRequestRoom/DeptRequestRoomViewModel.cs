using CRM.Booking.BookingService;
using CRM.Booking.Helper.OptionLst;
using CRM.Booking.ViewModel.DeptRequestRoom;
using GalaSoft.MvvmLight.Messaging;
using Newtonsoft.Json;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.IM.Helper;
using RollsMary.Share.IM.Service;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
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

            this.RegisterMessenger();

            //登录IM
            var xmpp = XMPPChatService.GetSingleton();
            xmpp.Login(LoginInfo.wUserId, XMPPHelper.LoginKey);
        }
        #region Events
        public void DeptReqRoomView_Unloaded(object sender, RoutedEventArgs e) {
            // 銷燬Messenger Listener，如果有嘅話
            this.UnRegisterMessenger();
            var xmpp = XMPPChatService.GetSingleton();
            xmpp.Logout();
        }

        public void RefreshDataButton_Click(object sender, RoutedEventArgs e) {
            this.ShowBusyCtrl = true;
            this.IsBusy = true;

            this.CalendarVM.LoadData();
            this.RoomRequestSummaryVM.LoadData();
            this.RoomRequestVM.LoadData();
        }
        #endregion

        private void RegisterMessenger() {
            // 先銷燬舊的Messenger Listener，如果有嘅話
            this.UnRegisterMessenger();

            Messenger.Default.Register<string>(typeof(DeptRequestRoomViewModel), typeof(RoomRequestViewModel), this.OnRecievedDeptRoomMessage);
            Messenger.Default.Register<string>(typeof(DeptRequestRoomViewModel), typeof(RoomResponseViewModel), this.OnRecievedDeptRoomMessage);
            Messenger.Default.Register<Tuple<string, string>>(typeof(DeptRequestRoomViewModel), "CRM", OnDeptRoomDataChanged);
        }

        private void UnRegisterMessenger() {
            //Messenger.Default.Unregister<string>(typeof(RoomRequestViewModel));
            //Messenger.Default.Unregister<string>(typeof(RoomResponseViewModel));
            Messenger.Default.Unregister<string>(typeof(DeptRequestRoomViewModel));
        }

        private void SetIsBusy() {
            if (this.ShowBusyCtrl) {
                this.IsBusy = CalendarVM.IsBusy || RoomRequestSummaryVM.IsBusy || RoomRequestVM.IsBusy;
                this.ShowBusyCtrl = this.IsBusy;
            }
        }

        private void OnRecievedDeptRoomMessage(string message) {
            switch (message) {
                case "Saved_Command":
                    this.CalendarVM.LoadData();
                    this.RoomRequestSummaryVM.LoadData();
                    break;
                default:
                    break;
            }
        }

        private void OnDeptRoomDataChanged(Tuple<string, string> message) {
            if (message != null) {
                var _queryName = message.Item1;
                var _changedData = message.Item2;

                try {
                    switch (_queryName) {
                        case "AllotmentHotelDaily": {
                                var _dateLst = JsonConvert.DeserializeObject<DateTime[]>(_changedData);
                                this.UpdateCalendarAndSummary(_dateLst);
                            }
                            break;
                        case "DeptRespRoom": {
                                var _repLst = JsonConvert.DeserializeObject<List<GetDeptResponseRoomLstResult>>(_changedData);
                                var _dateLst = _repLst.Select(item => this.SplitDaily(item.wStartDate, item.wEndDate)).SelectMany(dateLst => dateLst, (dateLst, date) => date).Distinct().ToArray();
                                this.UpdateCalendarAndSummary(_dateLst);
                            }
                            break;
                        default:
                            break;
                    }
                } catch {

                }
            }
        }

        private void UpdateCalendarAndSummary(DateTime[] pChangeDateLst) {
            if (pChangeDateLst?.Length > 0) {
                this.CalendarVM.LoadData(pChangeDateLst);
                this.RoomRequestSummaryVM.LoadData(pChangeDateLst);
            }
        }

        private List<DateTime> SplitDaily(DateTime pStartDate, DateTime pEndDate) {
            pStartDate = pStartDate.Date;
            pEndDate = pEndDate.Date;

            var _lst = new List<DateTime>();
            while (pStartDate <= pEndDate) {
                _lst.Add(pStartDate);
                pStartDate = pStartDate.AddDays(1);
            }

            return _lst;
        }
    }
}
