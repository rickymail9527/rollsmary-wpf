using CRM.Booking.BookingService;
using CRM.Booking.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public class FollowStaffScheduleViewModel : MvvmObserver {
        private readonly IBookingRepository __repositoty = new BookingRepository();
        private ReadOnlyObservableCollection<GetFollowStaffScheduleResult> __scheduleItems;

        public ReadOnlyObservableCollection<GetFollowStaffScheduleResult> ScheduleItems {
            get { return __scheduleItems; }
            set { this.SetValue(ref __scheduleItems, value); }

        }

        #region Events
        public void OnLoaded(object sender, RoutedEventArgs e) {
            this.LoadData();
        }
        #endregion

        #region LoadData
        private void LoadData() {
            this.IsBusy = true;
            GetFollowStaffScheduleRp _rp = null;

            BgWorker.DoWork(
                () => {
                    _rp = this.__repositoty.GetFollowStaffSchedule();
                },
                () => {
                    if (_rp?.msg == "OK") {
                        if (_rp.wLst?.Length > 0) {

                            this.ScheduleItems = new ReadOnlyObservableCollection<GetFollowStaffScheduleResult>(new ObservableCollection<GetFollowStaffScheduleResult>(Sort(_rp.wLst)));
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        if (_rp != null)
                            ShowMessage(DialogType.Error, _rp.msg);
                    }

                    this.IsBusy = false;
                },
                (e) => {
                    this.IsBusy = false;

                    ShowMessage(DialogType.Error, e.Message);
                }
            );
        }
        #endregion

        private List<GetFollowStaffScheduleResult> Sort(GetFollowStaffScheduleResult[] scheduleItems) {
            var sortLst = scheduleItems.OrderBy(item => item.UnCompletedQty == 0).
                                        ThenBy(item => item.UnCompletedQty).
                                        ThenBy(item => item.CompletedQty == 0).
                                        ThenBy(item => item.CompletedQty).ToList();
            return sortLst;
        }

    }
}
