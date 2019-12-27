using CRM.Booking.BookingService;
using CRM.Booking.Helper.OptionLst;
using CRM.Booking.Model;
using CRM.Booking.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper;
using RollsMary.Share.IM.Helper;
using RollsMary.Share.IM.IMChatService;
using RollsMary.Share.IM.Service;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Media;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public sealed class DeptRoomMsgViewModel : MvvmObserver {
        // 客人取消1(CL)、客人取消2(CL2)、需求更正(RU)、CS更正(CS_RU）
        // Save Action Comes from RoomResponseViewModel
        private Func<RoomResponseModel, Task<bool>> SaveDeptRespRoom { get; }

        private readonly IBookingRepository __repositoty = new BookingRepository();

        // Request
        private GetDeptRequestRoomLstResult __deptReqRoomResult;
        public GetDeptRequestRoomLstResult DeptReqRoomResult {
            get { return __deptReqRoomResult; }
            set { this.SetValue(ref __deptReqRoomResult, value); }
        }

        // Response
        private RoomResponseModel __deptRespRoomResult;
        public RoomResponseModel DeptRespRoomResult {
            get { return __deptRespRoomResult; }
            set { this.SetValue(ref __deptRespRoomResult, value); }
        }

        // 戶口身份
        private ObservableCollection<Option> __agentIdentityLst;
        public ObservableCollection<Option> AgentIdentityLst {
            get { return __agentIdentityLst; }
            set { this.SetValue(ref __agentIdentityLst, value); }
        }

        // 酒店
        private ObservableCollection<Option> __hotelLst;
        public ObservableCollection<Option> HotelLst {
            get { return __hotelLst; }
            set { this.SetValue(ref __hotelLst, value); }
        }

        // 房間類型
        private ObservableCollection<Option> __hotelRoomLst;
        public ObservableCollection<Option> HotelRoomLst {
            get { return __hotelRoomLst; }
            set { this.SetValue(ref __hotelRoomLst, value); }
        }

        // 需求狀態
        private static ReadOnlyObservableCollection<Option> __respStatusLst;
        public ReadOnlyObservableCollection<Option> RespStatusLst {
            get { return __respStatusLst ?? (__respStatusLst = new ReadOnlyObservableCollection<Option>(RequestRoomStatusLst.Get())); }
        }

        // 部門狀態
        private static ReadOnlyObservableCollection<Option> __deptStatusLst;
        public ReadOnlyObservableCollection<Option> DeptStatusLst {
            get { return __deptStatusLst ?? (__deptStatusLst = new ReadOnlyObservableCollection<Option>(Helper.OptionLst.DeptStatusLst.Get())); }
        }

        // 大單訂房數量
        private string __reqRoomQty;
        public string ReqRoomQty {
            get { return __reqRoomQty; }
            set { this.SetValue(ref __reqRoomQty, value); }
        }

        // 細單訂單數量
        private string __respRoomQty;
        public string RespRoomQty {
            get { return __respRoomQty; }
            set { this.SetValue(ref __respRoomQty, value); }
        }

        // 更改內容
        private string __content = string.Empty;
        public string Content {
            get { return __content; }
            set { this.SetValue(ref __content, value); }
        }

        #region Contructor
        public DeptRoomMsgViewModel(object pSaveDeptRespRoom, object pDeptRespRoom) {
            this.SaveDeptRespRoom = pSaveDeptRespRoom as Func<RoomResponseModel, Task<bool>>;
            this.DeptRespRoomResult = pDeptRespRoom as RoomResponseModel;
        }
        #endregion

        #region Event
        public async void OnLoaded(object sender, RoutedEventArgs e) {
            this.IsBusy = true;

            await this.LoadData(this.DeptRespRoomResult.DeptRequestRoomRid);

            this.IsBusy = false;
        }

        public async void SaveButton_Click(object sender, RoutedEventArgs e) {
            var _xmpp = XMPPChatService.GetSingleton();
            var _requestNo = this.DeptReqRoomResult.wRequestNo;
            if (_xmpp.IsSessionConflict && !string.IsNullOrWhiteSpace(this.Content)) {
                var _result = MessageBox.Show(RollsMary.Share.IM.Resources.Lang.msgSessionConflict, string.Empty, MessageBoxButton.YesNo);
                if (_result == MessageBoxResult.Yes) {
                    _xmpp.ExitRoom(XMPPHelper.RoomId_Prefix + _requestNo);
                    var result = await XMPPChatService.GetSingleton().Login(LoginInfo.wUserId, XMPPHelper.LoginKey);
                    if (!result) {
                        MessageBox.Show(RollsMary.Share.IM.Resources.Lang.msgReconnectFailure);

                        e.Handled = true;
                        return;
                    } else {
                        var _dept_crm = SysInfo.Department
                                .Where(x => (x.wUserLineGrp ?? string.Empty) == LoginInfo.wLineGrp && x.wIsRealDept == 'Y' && x.wCode?.ToUpper() == LoginInfo.wDept?.ToUpper())
                                .Select(x => x.wDeptCode_CRM).FirstOrDefault();
                        var __deptCd_CRM = _dept_crm.IsNull(LoginInfo.wDept?.ToUpper());
                        var _nickName = __deptCd_CRM + "_" + LoginInfo.wUserId + "_" + LoginInfo.wCName;

                        _xmpp.EnterRoom(_nickName, XMPPHelper.RoomId_Prefix + _requestNo);
                        _xmpp.ResetSessionConflict();
                    }
                }
            }

            if (this.DeptRespRoomResult?.RowId > 0) {
                var _oldCancelReason = this.DeptRespRoomResult.CancelReason;
                this.DeptRespRoomResult.CancelReason = this.Content.IsNull(string.Empty);

                this.IsBusy = true;
                var _isValide = await this.SaveDeptRespRoom(this.DeptRespRoomResult);
                this.IsBusy = false;

                // Save完后要清空，否則如果保存失敗，退出不保存，在外面改其他狀態，會影響到結果
                this.DeptRespRoomResult.CancelReason = _oldCancelReason;

                if (!_isValide) {
                    e.Handled = true;
                } else {
                    if (!string.IsNullOrWhiteSpace(this.Content) && this.DeptReqRoomResult != null) {
                        _xmpp.SendGroupChatMessage(this.Content, XMPPHelper.RoomId_Prefix + this.DeptReqRoomResult.wRequestNo);

                        new IMChatRepository().SetDeptRoomSunPeopleIMMessage(new SetDeptRoomSunPeopleIMMessageRt { pRequestNo = this.DeptReqRoomResult.wRequestNo, pSender = LoginInfo.wUserId });
                    }
                }
            }
        }
        #endregion

        #region Load Data
        private async Task LoadData(long pDeptReqRoomRid) {
            IEnumerable<Option> _agentIdentityLst = null;
            ObservableCollection<Option> _hotelLst = null;
            ObservableCollection<Option> _hotelRoomLst = null;
            GetDeptRequestRoomLstRp _reqRp = null;

            await Task.Run(() => {
                Parallel.Invoke(
                    () => _agentIdentityLst = AgentIdentityDtlLst.Options,
                    () => _hotelLst = Helper.OptionLst.HotelLst.Get(null, false),
                    () => _hotelRoomLst = this.LoadHotelRoomLst(),
                    () => _reqRp = this.LoadDeptRequestRoomByRowId(pDeptReqRoomRid)
                );
            });

            this.HotelLst = _hotelLst;
            this.HotelRoomLst = _hotelRoomLst;
            this.LoadAgentIdentityDataCallback(_agentIdentityLst);
            this.LoadDeptRequestRoomByRowIdCallback(_reqRp);
            this.LoadDeptResponseRoomCallback();
        }

        private GetDeptRequestRoomLstRp LoadDeptRequestRoomByRowId(long pDeptRequestRid) {
            try {
                return this.LoadDeptRequestRoom(1, 15, new[] { $"pDeptReqRoomRid=\"{pDeptRequestRid}\"" }, null);
            } catch (Exception e) {
                return new GetDeptRequestRoomLstRp { msg = e.Message };
            }
        }

        private GetDeptRequestRoomLstRp LoadDeptRequestRoom(int pPageNum, int pPageSize, string[] filters, string sortRule) {
            string pFilterXML = $"<Filter {string.Join(" ", filters?.Where(filter => !string.IsNullOrWhiteSpace(filter)))} />";
            var _rt = new GetDeptRequestRoomLstRt {
                pFilterXML = pFilterXML,
                bSort = sortRule,
                bPageNum = pPageNum > 0 ? pPageNum : 1,
                bPageSize = pPageSize > 0 ? pPageSize : 15,
                bIp = LoginInfo.wCurrentIp
            };

            return this.__repositoty.GetDeptRequestRoomLst(_rt);
        }

        private void LoadDeptRequestRoomByRowIdCallback(GetDeptRequestRoomLstRp _rp) {
            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    var _result = _rp.wLst[0];
                    this.DeptReqRoomResult = _result;

                    var _qty = new List<string>();
                    if (_result.wBigBedQty > 0) {
                        _qty.Add($"{Lang.txtBigBedRoomTitle}({_result.wBigBedQty})");
                    }

                    if (_result.wTwinBedQty > 0) {
                        _qty.Add($"{Lang.txtDoubleBedRoomTitle}({_result.wTwinBedQty})");
                    }

                    if (_result.wSuiteRoom1Qty > 0) {
                        _qty.Add($"{Lang.txtSuiteRoomTitle}({_result.wSuiteRoom1Qty})");
                    }

                    if (_result.wSuiteRoom2Qty > 0) {
                        _qty.Add($"{Lang.txtSuiteRoomTitle}2({_result.wSuiteRoom2Qty})");
                    }

                    if (_result.wSuiteRoom3Qty > 0) {
                        _qty.Add($"{Lang.txtSuiteRoomTitle}3({_result.wSuiteRoom3Qty})");
                    }

                    this.ReqRoomQty = string.Join("，", _qty);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, _rp.msg);
            }
        }

        private void LoadDeptResponseRoomCallback() {
            var _result = this.DeptRespRoomResult;

            var _qty = new List<string>();
            if (_result.BigBedRoomQty > 0) {
                _qty.Add($"{Lang.txtBigBedRoomTitle}({_result.BigBedRoomQty})");
            }

            if (_result.DoubleBedRoomQty > 0) {
                _qty.Add($"{Lang.txtDoubleBedRoomTitle}({_result.DoubleBedRoomQty})");
            }

            if (_result.SuiteRoom1Qty > 0) {
                _qty.Add($"{Lang.txtSuiteRoomTitle}({_result.SuiteRoom1Qty})");
            }

            if (_result.SuiteRoom2Qty > 0) {
                _qty.Add($"{Lang.txtSuiteRoomTitle}2({_result.SuiteRoom2Qty})");
            }

            if (_result.SuiteRoom3Qty > 0) {
                _qty.Add($"{Lang.txtSuiteRoomTitle}3({_result.SuiteRoom3Qty})");
            }

            this.RespRoomQty = string.Join("，", _qty);
        }

        private void LoadAgentIdentityDataCallback(IEnumerable<Option> agentIdentityLst) {
            var _lst = agentIdentityLst.Select(item => new Option { Key = item.Key, Title = item.Title, Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wDescr)) });

            this.AgentIdentityLst = new ObservableCollection<Option>(_lst);
        }

        private ObservableCollection<Option> LoadHotelRoomLst() {
            var _lst = Helper.OptionLst.HotelRoomLst.Get();
            var _hotelRoomLst = new ObservableCollection<Option>();
            _hotelRoomLst.AddRange(_lst?.Select(item => new Option { Key = item.wCode, KeyID = item.RowID, Title = item.wName, IsEnabled = item.wStatus == 'A' }));

            return _hotelRoomLst;
        }
        #endregion
    }
}
