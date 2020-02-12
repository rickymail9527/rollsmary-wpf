using CRM.Booking.BookingService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public sealed class DeptReqRoomFollowSummaryViewModel : DeptRoomBase {
        private ObservableCollection<GetDeptReqRoomFollowSummaryResult> __followSummaryLst;
        public ObservableCollection<GetDeptReqRoomFollowSummaryResult> FollowSummaryLst {
            get { return __followSummaryLst; }
            set { this.SetValue(ref __followSummaryLst, value); }
        }

        public async void OnLoaded(object sender, RoutedEventArgs e) {
            this.IsBusy = true;

            await this.LoadDeptReqRoomFollowSummary();

            this.IsBusy = false;
        }

        private async Task LoadDeptReqRoomFollowSummary() {
            var _rp = default(GetDeptReqRoomFollowSummaryRp);

            try {
                var _rt = new GetDeptReqRoomFollowSummaryRt {
                    pUserRID = LoginInfo.wUserRid.GetValueOrDefault(0),
                    pDeptCd = this.DeptCd,
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                _rp = await Task.Run(() => Repository.GetDeptReqRoomFollowSummary(_rt));
            } catch (Exception e) {
                _rp = new GetDeptReqRoomFollowSummaryRp { msg = e.Message };
            } finally {
                this.LoadDeptReqRoomFollowSummaryCallback(_rp);
            }
        }

        private void LoadDeptReqRoomFollowSummaryCallback(GetDeptReqRoomFollowSummaryRp _rp) {
            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    var _lst = _rp.wLst.OrderBy(item => item.UnCompletedQty == 0)
                                       .ThenBy(item => item.UnCompletedQty)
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
