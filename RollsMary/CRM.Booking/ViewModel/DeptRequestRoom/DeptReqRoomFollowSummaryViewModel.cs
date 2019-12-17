using CRM.Booking.BookingService;
using CRM.Booking.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public class DeptReqRoomFollowSummaryViewModel : DeptRoomBase {
        private readonly IBookingRepository __repositoty = new BookingRepository();
        private ReadOnlyObservableCollection<GetDeptReqRoomFollowSummaryResult> __followSummaryItems;
        private string __deptCd;

        public DeptReqRoomFollowSummaryViewModel(string pDeptCd) {
            __deptCd = pDeptCd;
        }

        public ReadOnlyObservableCollection<GetDeptReqRoomFollowSummaryResult> FollowSummaryItems {
            get { return __followSummaryItems; }
            set { this.SetValue(ref __followSummaryItems, value); }

        }

        #region Events
        public void OnLoaded(object sender, RoutedEventArgs e) {
            this.LoadData();
        }
        #endregion



        #region LoadData
        private void LoadData() {
            this.IsBusy = true;
            GetDeptReqRoomFollowSummaryRp _rp = null;
            GetDeptReqRoomFollowSummaryRt _rt = new GetDeptReqRoomFollowSummaryRt {
                pDeptCd = __deptCd,
                pLangCd = LoginInfo.wUsrSysLang
            };
            BgWorker.DoWork(
                () => {
                    _rp = this.__repositoty.GetDeptReqRoomFollowSummary(_rt);

                },
                    () => {
                        if (_rp?.msg == "OK") {
                            if (_rp.wLst?.Length > 0) {

                                this.FollowSummaryItems = new ReadOnlyObservableCollection<GetDeptReqRoomFollowSummaryResult>(
                                    new ObservableCollection<GetDeptReqRoomFollowSummaryResult>(Sort(_rp.wLst)));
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

        private List<GetDeptReqRoomFollowSummaryResult> Sort(GetDeptReqRoomFollowSummaryResult[] followSummaryItems) {
            var sortLst = followSummaryItems.OrderBy(item => item.UnCompletedQty == 0).
                                             ThenBy(item => item.UnCompletedQty).
                                             ThenBy(item => item.CompletedQty == 0).
                                             ThenBy(item => item.CompletedQty).ToList();

            sortLst.Where(item => item.FollowStaff.Length > 9).
                    Foreach(item => item.FollowStaff = item.FollowStaff.Replace(item.FollowStaff, item.FollowStaff.Substring(0, 9) + "..."));
            return sortLst;
        }

    }
}
