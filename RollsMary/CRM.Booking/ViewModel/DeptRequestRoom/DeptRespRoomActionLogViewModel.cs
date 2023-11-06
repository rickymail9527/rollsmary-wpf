using CRM.Booking.BookingService;
using CRM.Booking.Helper.OptionLst;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public sealed class DeptRespRoomActionLogViewModel : DeptRoomBase {
        // 部門酒店訂單
        private long DeptReqRoomRID { get; }
        // 部門酒店訂單回覆
        private long DeptRespRoomRID { get; }

        // 部門狀態
        private ReadOnlyCollection<Option> __deptStatusLst;
        public ReadOnlyCollection<Option> DeptStatusLst {
            get { return __deptStatusLst ?? (__deptStatusLst = DeptRoomOptions.GetDeptStatusLst(false)); }
        }

        // 需求狀態
        private ReadOnlyCollection<Option> __respStatusLst;
        public ReadOnlyCollection<Option> RespStatusLst {
            get { return __respStatusLst ?? (__respStatusLst = DeptRoomOptions.GetRequestStatusLst(false)); }
        }

        private ReadOnlyCollection<GetDeptRoomActionLogByDeptRespRoomRidResult> __deptRoomActionLogLst;
        public ReadOnlyCollection<GetDeptRoomActionLogByDeptRespRoomRidResult> DeptRoomActionLogLst {
            get { return __deptRoomActionLogLst; }
            set { this.SetValue(ref __deptRoomActionLogLst, value); }
        }

        #region CONTRUCTOR
        public DeptRespRoomActionLogViewModel(long pDeptReqRoomRID, long pDeptRespRoomRID) {
            this.DeptReqRoomRID = pDeptReqRoomRID;
            this.DeptRespRoomRID = pDeptRespRoomRID;
        }
        #endregion

        public async void OnLoaded(object sender, RoutedEventArgs e) {
            this.IsBusy = true;

            await this.DeptRespRoomActionLog(this.DeptRespRoomRID);

            this.IsBusy = false;
        }

        private async Task DeptRespRoomActionLog(long pDeptRespRoomRID) {
            var _rp = default(GetDeptRoomActionLogByDeptRespRoomRidRp);

            try {
                var _rt = new GetDeptRoomActionLogByDeptRespRoomRidRt {
                    pDeptRespRoomRid = pDeptRespRoomRID,
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                _rp = await Task.Run(() => Repository.GetDeptRoomActionLogByDeptRespRoomRid(_rt));
            } catch (Exception e) {
                _rp = new GetDeptRoomActionLogByDeptRespRoomRidRp { msg = e.Message };
            } finally {
                this.DeptRespRoomActionLogCallback(_rp);
            }
        }

        private void DeptRespRoomActionLogCallback(GetDeptRoomActionLogByDeptRespRoomRidRp _rp) {
            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    _rp.wLst.Foreach(item => {
                        var _deptStauts = this.DeptStatusLst.FirstOrDefault(x => x.Key == item.wDeptStatus);
                        if (_deptStauts != null) {
                            item.wDeptStatusName = _deptStauts.Title;
                            item.wDeptStatusColor = _deptStauts.Color.ToString();
                        }

                        var _respStauts = this.RespStatusLst.FirstOrDefault(x => x.Key == item.wRepStatus);
                        if (_respStauts != null) {
                            item.wRepStatusName = _respStauts.Title;
                            item.wRepStatusColor = _respStauts.Color.ToString();
                        }
                    });

                    this.DeptRoomActionLogLst = new ReadOnlyCollection<GetDeptRoomActionLogByDeptRespRoomRidResult>(_rp.wLst);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                if (_rp != null) {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            }
        }
    }
}
