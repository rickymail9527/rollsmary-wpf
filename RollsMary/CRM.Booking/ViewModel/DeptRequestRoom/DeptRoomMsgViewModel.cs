using CRM.Booking.BookingService;
using CRM.Booking.Helper.OptionLst;
using CRM.Booking.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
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

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public sealed class DeptRoomMsgViewModel : DeptRoomBase {
        // 客人取消1(CL)、客人取消2(CL2)、需求更正(RU)、CS更正(CS_RU）
        // Save Action Comes from RoomResponseViewModel
        private Func<RoomResponseModel, Task<bool>> SaveDeptRespRoom { get; }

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
        private static ReadOnlyCollection<Option> __agentIdentityLst;
        public ReadOnlyCollection<Option> AgentIdentityLst {
            get { return __agentIdentityLst ?? (__agentIdentityLst = DeptRoomOptions.GetAgentIdentityTypeLst()); }
        }

        // 酒店
        private ReadOnlyCollection<Option> __hotelLst;
        public ReadOnlyCollection<Option> HotelLst {
            get { return __hotelLst ?? (__hotelLst = DeptRoomOptions.GetHotelLst(null, false, true)); }
        }

        // 房間類型
        private ReadOnlyCollection<Option> __hotelRoomLst;
        public ReadOnlyCollection<Option> HotelRoomLst {
            get { return __hotelRoomLst ?? (__hotelRoomLst = DeptRoomOptions.GetHotelRoomLst(null)); }
        }

        // 需求狀態
        private static ReadOnlyCollection<Option> __respStatusLst;
        public ReadOnlyCollection<Option> RespStatusLst {
            get { return __respStatusLst ?? (__respStatusLst = DeptRoomOptions.GetRequestStatusLst(false)); }
        }

        // 部門狀態
        private static ReadOnlyCollection<Option> __deptStatusLst;
        public ReadOnlyCollection<Option> DeptStatusLst {
            get { return __deptStatusLst ?? (__deptStatusLst = DeptRoomOptions.GetDeptStatusLst(false)); }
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

            await this.LoadDeptRequestRoom(this.DeptRespRoomResult.DeptRequestRoomRid);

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
        private async Task LoadDeptRequestRoom(long pDeptRequestRID) {
            var _rp = default(GetDeptRequestRoomLstRp);

            try {
                var _rt = new GetDeptRequestRoomLstRt {
                    pFilterXML = $"<Filter pDeptReqRoomRid =\"{pDeptRequestRID}\" />",
                    bSort = null,
                    bPageNum = 1,
                    bPageSize = 15,
                    bIp = LoginInfo.wCurrentIp
                };

                _rp = await Task.Run(() => Repository.GetDeptRequestRoomLst(_rt));
            } catch (Exception e) {
                _rp = new GetDeptRequestRoomLstRp { msg = e.Message };
            } finally {
                this.LoadDeptRequestRoomCallback(_rp);
                this.LoadDeptRespRoomCallback(this.DeptRespRoomResult);
            }
        }

        private void LoadDeptRequestRoomCallback(GetDeptRequestRoomLstRp _rp) {
            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    var _result = this.DeptReqRoomResult = _rp.wLst[0];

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

        private void LoadDeptRespRoomCallback(RoomResponseModel result) {
            var _qty = new List<string>();

            if (result.BigBedRoomQty > 0) {
                _qty.Add($"{Lang.txtBigBedRoomTitle}({result.BigBedRoomQty})");
            }

            if (result.DoubleBedRoomQty > 0) {
                _qty.Add($"{Lang.txtDoubleBedRoomTitle}({result.DoubleBedRoomQty})");
            }

            if (result.SuiteRoom1Qty > 0) {
                _qty.Add($"{Lang.txtSuiteRoomTitle}({result.SuiteRoom1Qty})");
            }

            if (result.SuiteRoom2Qty > 0) {
                _qty.Add($"{Lang.txtSuiteRoomTitle}2({result.SuiteRoom2Qty})");
            }

            if (result.SuiteRoom3Qty > 0) {
                _qty.Add($"{Lang.txtSuiteRoomTitle}3({result.SuiteRoom3Qty})");
            }

            this.RespRoomQty = string.Join("，", _qty);
        }
        #endregion
    }
}
