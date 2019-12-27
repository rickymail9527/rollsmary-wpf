using CRM.Booking.BookingService;
using CRM.Booking.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public class DeptReqRoomFollowSummaryViewModel : DeptRoomBase {
        private string __deptCd;

        private readonly IBookingRepository __repositoty = new BookingRepository();

        private ObservableCollection<GetDeptReqRoomFollowSummaryResult> __followSummaryLst;
        public ObservableCollection<GetDeptReqRoomFollowSummaryResult> FollowSummaryLst {
            get { return __followSummaryLst ?? (__followSummaryLst = new ObservableCollection<GetDeptReqRoomFollowSummaryResult>()); }
            set { this.SetValue(ref __followSummaryLst, value); }

        }

        public DeptReqRoomFollowSummaryViewModel(string pDeptCd) {
            __deptCd = pDeptCd;
        }

        public void OnLoaded(object sender, RoutedEventArgs e) {
            this.LoadData();
        }

        private async void LoadData() {
            this.IsBusy = true;

            var _rp = await Task.Run(() => this.LoadDeptReqRoomFollowSummary(this.__deptCd));

            this.LoadDeptReqRoomFollowSummaryCallback(_rp);

            this.IsBusy = false;
        }

        private GetDeptReqRoomFollowSummaryRp LoadDeptReqRoomFollowSummary(string pDeptCd) {
            try {
                var _rt = new GetDeptReqRoomFollowSummaryRt {
                    pDeptCd = pDeptCd,
                    pLangCd = LoginInfo.wUsrSysLang
                };

                return this.__repositoty.GetDeptReqRoomFollowSummary(_rt);
            } catch (Exception e) {
                return new GetDeptReqRoomFollowSummaryRp { msg = e.Message };
            }
        }

        private void LoadDeptReqRoomFollowSummaryCallback(GetDeptReqRoomFollowSummaryRp _rp) {
            this.FollowSummaryLst.Clear();

            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    var _lst = _rp.wLst.OrderBy(item => item.UnCompletedQty == 0)
                                       .ThenBy(item => item.UnCompletedQty)
                                       .ThenBy(item => item.CompletedQty == 0)
                                       .ThenBy(item => item.CompletedQty).ToList();

                    this.FollowSummaryLst = new ObservableCollection<GetDeptReqRoomFollowSummaryResult>(_lst);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, _rp.msg);
            }
        }
    }
}
