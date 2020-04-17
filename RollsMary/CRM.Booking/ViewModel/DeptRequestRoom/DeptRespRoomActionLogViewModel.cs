using CRM.Booking.BookingService;
using CRM.Booking.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public class DeptRespRoomActionLogViewModel : MvvmObserver {
        // 部門酒店訂單
        private long __deptReqRoomRid;
        // 部門酒店訂單回覆
        private long __deptRespRoomRid;
        private readonly IBookingRepository __repositoty = new BookingRepository();

        // 部門狀態
        private ReadOnlyObservableCollection<Option> __deptStatusLst;
        public ReadOnlyObservableCollection<Option> DeptStatusLst {
            get { return __deptStatusLst ?? (__deptStatusLst = new ReadOnlyObservableCollection<Option>(Helper.OptionLst.DeptStatusLst.Get())); }
        }

        // 需求狀態
        private ReadOnlyObservableCollection<Option> __respStatusLst;
        public ReadOnlyObservableCollection<Option> RespStatusLst {
            get { return __respStatusLst ?? (__respStatusLst = new ReadOnlyObservableCollection<Option>(Helper.OptionLst.RequestRoomStatusLst.Get())); }
        }

        private ReadOnlyObservableCollection<GetDeptRoomActionLogByDeptRespRoomRidResult> __deptRoomActionLogLst;
        public ReadOnlyObservableCollection<GetDeptRoomActionLogByDeptRespRoomRidResult> DeptRoomActionLogLst {
            get { return __deptRoomActionLogLst; }
            set { this.SetValue(ref __deptRoomActionLogLst, value); }
        }

        #region Contructor
        public DeptRespRoomActionLogViewModel(long pDeptReqRoomRid, long pDeptRespRoomRid) {
            this.__deptReqRoomRid = pDeptReqRoomRid;
            this.__deptRespRoomRid = pDeptRespRoomRid;
        }
        #endregion

        public void OnLoaded(object sender, RoutedEventArgs e) {
            this.LoadData(this.__deptRespRoomRid);
        }

        private void LoadData(long pDeptRespRoomRid) {
            this.IsBusy = true;

            GetDeptRoomActionLogByDeptRespRoomRidRp _rp = null;

            BgWorker.DoWork(
                () => {
                    var _rt = new GetDeptRoomActionLogByDeptRespRoomRidRt {
                        pDeptRespRoomRid = pDeptRespRoomRid,
                        pLangCd = LoginInfo.wUsrSysLang,
                        bIp = LoginInfo.wCurrentIp
                    };

                    _rp = this.__repositoty.GetDeptRoomActionLogByDeptRespRoomRid(_rt);
                },
                () => {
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

                            this.DeptRoomActionLogLst = new ReadOnlyObservableCollection<GetDeptRoomActionLogByDeptRespRoomRidResult>(new ObservableCollection<GetDeptRoomActionLogByDeptRespRoomRidResult>(_rp.wLst));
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
    }
}
