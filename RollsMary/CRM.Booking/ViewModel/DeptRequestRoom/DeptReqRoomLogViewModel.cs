using CRM.Booking.BookingService;
using CRM.Booking.Helper.OptionLst;
using CRM.Booking.Model;
using GalaSoft.MvvmLight.Command;
using Newtonsoft.Json;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public sealed class DeptReqRoomLogViewModel : DeptRoomBase {
        private string __logSortPropertyName;
        private ListSortDirection __logSortDirection;

        private BackgroundWorker __bgWorker;
        private List<DeptRoomLogModel> __editDeptRoomLogHistory = new List<DeptRoomLogModel>();

        private string __agentCodeIn;
        public string AgentCodeIn {
            get { return __agentCodeIn; }
            set { this.SetValue(ref __agentCodeIn, value); }
        }

        // 當前選中的訂房備註（保存、刪除需要用，Click界面保存、刪除Button會傳參數過來）
        public DeptRoomLogModel SelectedDeptRoomLog { get; set; }

        private ReadOnlyCollection<Option> __requestStatusLst;
        public ReadOnlyCollection<Option> RequestStatusLst {
            get { return __requestStatusLst ?? (__requestStatusLst = DeptRoomOptions.GetRequestStatusLst(false)); }
        }

        private ObservableCollection<GetDeptRequestRoomLstByAgentCodeResult> __roomRequestLst;
        public ObservableCollection<GetDeptRequestRoomLstByAgentCodeResult> RoomRequestLst {
            get { return __roomRequestLst ?? (__roomRequestLst = new ObservableCollection<GetDeptRequestRoomLstByAgentCodeResult>()); }
        }

        private ObservableCollection<DeptRoomLogModel> __deptRoomLogLst;
        public ObservableCollection<DeptRoomLogModel> DeptRoomLogLst {
            get { return __deptRoomLogLst ?? (__deptRoomLogLst = new ObservableCollection<DeptRoomLogModel>()); }
        }

        #region 訂房備註權限
        // 是否允許搜索戶口訂房記錄
        public override bool IsSearchEnabled => this.CheckCommand_Enable(CommandLst.SearchCommand);
        // 是否允許添加訂房備註
        public override bool IsAddEnabled => this.CheckCommand_Enable(CommandLst.AddCommand);
        // 是否允許保存訂房備註
        public override bool IsSaveEnabled => this.CheckCommand_Enable(CommandLst.SaveCommand);
        // 是否允許刪除訂房備註
        public override bool IsDeleteEnabled => this.CheckCommand_Enable(CommandLst.DelCommand);
        #endregion

        #region ICOMMAND
        public ICommand DeptRoomSearchCommand => this.Binding_RelayCommand(CommandLst.SearchCommand);

        public ICommand DeptRoomLogSaveCommand => this.Binding_RelayCommand(CommandLst.SaveCommand);

        public ICommand DeptRoomLogDeleteCommand => this.Binding_RelayCommand(CommandLst.DelCommand);

        public ICommand ReqRoomFollowSortCommand => new RelayCommand<object>(this.SortReqRoomFollow);

        public ICommand ReqRoomLogSortCommand => new RelayCommand<object>(this.SortReqRoomLog);
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            this.FunctionCd = "DEPTREQUESTROOM_LOG";

            base.Set_ViewModel();
        }

        public override bool Before_SaveCommand() {
            var _deptRoomLog = this.SelectedDeptRoomLog;
            var _message = string.Empty;
            if (!ValidatorUtil.IsValid(_deptRoomLog, out _message)) {
                var propertyValue = typeof(Lang).GetProperty(_message).GetValue(null, null);

                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, propertyValue == null ? _message : propertyValue));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public async override void Run_SaveCommand() {
            // 定義臨時變量，防止異常保存，其他操作把__editDeptRoomLog清空了
            var _deptRoomLog = this.SelectedDeptRoomLog;
            if (_deptRoomLog?.IsBusy == false) {
                _deptRoomLog.IsBusy = true;

                var _actionType = _deptRoomLog.RowId > 0 ? 'U' : 'I';
                var _rp = await Task.Run(() => this.SaveDeptReqRoomLog(_deptRoomLog, _actionType));
                if (_rp?.msg == "OK") {
                    if (_rp.RowID > 0) {
                        _deptRoomLog.RowId = _rp.RowID;
                        _deptRoomLog.IsEdit = false;

                        // 刪除Edit Record History（Edit時才會有History, New時沒有）
                        this.__editDeptRoomLogHistory.Remove(item => item.RowId == _deptRoomLog.RowId);

                        await this.LoadDeptReqRoomLogByRowId(_deptRoomLog, _rp.RowID);

                        var _lst = this.SortReqRoomLog(this.DeptRoomLogLst);
                        this.DeptRoomLogLst.Clear();
                        this.DeptRoomLogLst.AddRange(_lst);
                    }
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }

                _deptRoomLog.IsBusy = false;
            }
        }

        public override bool Before_DelCommand() {
            if (this.SelectedDeptRoomLog?.RowId <= 0) {
                this.DeptRoomLogLst.Remove(this.SelectedDeptRoomLog);

                return false;
            }

            return base.Before_DelCommand();
        }

        public async override void Run_DelCommand() {
            // 定義臨時變量，防止異常保存，其他操作把__editDeptRoomLog清空了
            var _deptRoomLog = this.SelectedDeptRoomLog;
            if (_deptRoomLog?.IsBusy == false) {
                _deptRoomLog.IsBusy = true;

                var _rp = await Task.Run(() => this.SaveDeptReqRoomLog(_deptRoomLog, 'D'));
                if (_rp?.msg == "OK") {
                    this.DeptRoomLogLst.Remove(_deptRoomLog);
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }

                _deptRoomLog.IsBusy = false;
            }
        }

        public override void Run_SearchCommand() {
            if (string.IsNullOrWhiteSpace(this.AgentCodeIn)) {
                ShowMessage(DialogType.Error, string.Format(Lang.msgNullEmptyOrWhiteSpaceError, Lang.txtAgentCodeInTitle));
            } else {
                this.LoadData(this.AgentCodeIn);
            }
        }
        #endregion

        #region EVENT FUNCTIONS
        public void Search(string agentCodeIn) {
            if (!this.IsSearchEnabled) {
                ShowMessage(DialogType.Caution, Lang.global_msgUNAUTHORIZED);
            }
        }

        public void AddDeptRoomLog(string agentCodeIn) {
            if (string.IsNullOrWhiteSpace(agentCodeIn)) {
                ShowMessage(DialogType.Error, string.Format(Lang.msgNullEmptyOrWhiteSpaceError, Lang.txtAgentCodeInTitle));
            } else {
                this.DeptRoomLogLst.Insert(0, new DeptRoomLogModel { IsEdit = true, AgentCodeIn = agentCodeIn });
            }
        }

        public void EditDeptRoomLog(DeptRoomLogModel log) {
            if (log?.IsEditabled == true) {
                log.IsEdit = true;

                // 保存一份備份，留待Click Cancel Button時恢復舊數據
                var _copyLog = new DeptRoomLogModel();
                RollsMary.Share.Utils.CopyClassProperties(log, ref _copyLog);
                this.__editDeptRoomLogHistory.Add(_copyLog);
            }
        }

        public void CancelEditDeptRoomLog(DeptRoomLogModel log) {
            if (log == null) {

            } else if (log.RowId <= 0) {
                this.DeptRoomLogLst.Remove(log);
            } else {
                // 恢復顯示舊數據
                var _historyLog = this.__editDeptRoomLogHistory.FirstOrDefault(item => item.RowId == log.RowId);
                if (_historyLog != null) {
                    string _oldValue = JsonConvert.SerializeObject(_historyLog);
                    string _newValue = JsonConvert.SerializeObject(log);
                    bool _isCancelled = _oldValue == _newValue ? true : MessageBox.Show(Lang.msgConfirmSaveOrNotBeforeExit, Lang.global_txtAskConfirm, MessageBoxButton.YesNo) != MessageBoxResult.Yes;

                    if (_isCancelled) {
                        RollsMary.Share.Utils.CopyClassProperties(_historyLog, ref log);
                        this.__editDeptRoomLogHistory.Remove(item => item.RowId == _historyLog.RowId);

                        log.IsEdit = false;
                    } else {
                        this.SelectedDeptRoomLog = log;
                        this.DeptRoomLogSaveCommand?.Execute(log);
                    }
                }
            }
        }
        #endregion

        #region LOAD DATA
        private async Task LoadDeptReqRoomLogByRowId(DeptRoomLogModel deptRoomLog, long deptRoomLogRid) {
            var _rp = default(GetDeptReqRoomLogByRowIdRp);

            try {
                var _rt = new GetDeptReqRoomLogByRowIdRt {
                    pRowId = deptRoomLogRid,
                    bIp = LoginInfo.wCurrentIp
                };

                _rp = await Task.Run(() => deptRoomLogRid <= 0 ? null : Repository.GetDeptReqRoomLogByRowId(_rt));
            } catch (Exception e) {
                _rp = new GetDeptReqRoomLogByRowIdRp { msg = e.Message };
            } finally {
                if (_rp?.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        this.SetDeptRoomLogModel(ref deptRoomLog, _rp.wLst[0]);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            }
        }

        private void LoadData(string agentCodeIn) {
            this.IsBusy = true;

            GetDeptReqRoomLogLstRp _logRp = null;
            GetDeptRequestRoomLstByAgentCodeRp _roomRp = null;

            this.__bgWorker?.CancelAsync();
            this.__bgWorker = BgWorker.DoWork(
                () => Parallel.Invoke(
                    () => _logRp = this.LoadDeptReqRoomLog(agentCodeIn, 1, int.MaxValue),
                    () => _roomRp = this.LoadDeptRequestRoomLst(agentCodeIn, 1, int.MaxValue)
                ),
                () => {
                    this.LoadDeptReqRoomLogCallback(_logRp);
                    this.LoadDeptRequestRoomLstCallback(_roomRp);

                    this.IsBusy = false;
                },
                (e) => {
                    this.IsBusy = false;
                }
            );
        }

        private GetDeptReqRoomLogLstRp LoadDeptReqRoomLog(string pAgentCodeIn, int pPageNum, int pPageSize) {
            try {
                var _rt = new GetDeptReqRoomLogLstRt {
                    pAgentCodeIn = pAgentCodeIn,
                    bPageNum = pPageNum,
                    bPageSize = pPageSize,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                return string.IsNullOrWhiteSpace(pAgentCodeIn) ? null : Repository.GetDeptReqRoomLogLst(_rt);
            } catch (Exception e) {
                return new GetDeptReqRoomLogLstRp { msg = e.Message };
            }
        }

        private void LoadDeptReqRoomLogCallback(GetDeptReqRoomLogLstRp _rp) {
            this.DeptRoomLogLst.Clear();

            if (_rp?.msg == "OK") {
                var _lst = this.SortReqRoomLog(_rp.wLst?.Select(item => this.SetDeptRoomLogModel(item)));
                this.DeptRoomLogLst.AddRange(_lst);
            } else {
                if (_rp != null) {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            }
        }

        private GetDeptRequestRoomLstByAgentCodeRp LoadDeptRequestRoomLst(string pAgentCodeIn, int pPageNum, int pPageSize) {
            try {
                var _rt = new GetDeptRequestRoomLstByAgentCodeRt {
                    pAgentCodeIn = pAgentCodeIn,
                    bPageNum = pPageNum,
                    bPageSize = pPageSize,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                return string.IsNullOrWhiteSpace(pAgentCodeIn) ? null : Repository.GetDeptRequestRoomLstByAgentCode(_rt);
            } catch (Exception e) {
                return new GetDeptRequestRoomLstByAgentCodeRp { msg = e.Message };
            }
        }

        private void LoadDeptRequestRoomLstCallback(GetDeptRequestRoomLstByAgentCodeRp _rp) {
            this.RoomRequestLst.Clear();

            if (_rp?.msg == "OK") {
                this.RoomRequestLst.AddRange(_rp.wLst);
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, _rp.msg);
            }
        }
        #endregion

        #region Sort Lst
        private void SortReqRoomFollow(object param) {
            if (param != null) {
                var direction = (ListSortDirection)param.GetType().GetProperty("Direction").GetValue(param);
                if (direction == ListSortDirection.Ascending) {
                    var sortLst = this.RoomRequestLst.OrderBy(item => item.wFollowDept).ThenBy(item => item.wFollowedUsr).ToArray();

                    this.RoomRequestLst.Clear();
                    this.RoomRequestLst.AddRange(sortLst);
                } else {
                    var sortLst = this.RoomRequestLst.OrderByDescending(item => item.wFollowDept).ThenByDescending(item => item.wFollowedUsr).ToArray();

                    this.RoomRequestLst.Clear();
                    this.RoomRequestLst.AddRange(sortLst);
                }
            }
        }

        private void SortReqRoomLog(object param) {
            if (param != null) {
                var listView = (ListView)param.GetType().GetProperty("ListView").GetValue(param);
                var propertyName = (string)param.GetType().GetProperty("PropertyName").GetValue(param);
                var direction = (ListSortDirection)param.GetType().GetProperty("Direction").GetValue(param);

                this.__logSortPropertyName = propertyName;
                this.__logSortDirection = direction;

                var _lst = this.SortReqRoomLog(this.DeptRoomLogLst);
                this.DeptRoomLogLst.Clear();
                this.DeptRoomLogLst.AddRange(_lst);
            }
        }

        private DeptRoomLogModel[] SortReqRoomLog(IEnumerable<DeptRoomLogModel> lst) {
            var _lst = lst?.OrderByDescending(item => item.IsHighly);

            switch (this.__logSortPropertyName) {
                case "RemarkDate":
                    _lst = this.__logSortDirection == ListSortDirection.Ascending ? _lst.ThenBy(item => item.RemarkDate).ThenBy(item => item.RemarkTime) : _lst.ThenByDescending(item => item.RemarkDate).ThenByDescending(item => item.RemarkTime);
                    break;
                case "Remark":
                    _lst = this.__logSortDirection == ListSortDirection.Ascending ? _lst.ThenBy(item => item.Remark) : _lst.ThenByDescending(item => item.Remark);
                    break;
                case "UpdBy":
                    _lst = this.__logSortDirection == ListSortDirection.Ascending ? _lst.ThenBy(item => item.UpdBy) : _lst.ThenByDescending(item => item.UpdBy);
                    break;
                case "UpdDt":
                    _lst = this.__logSortDirection == ListSortDirection.Ascending ? _lst.ThenBy(item => item.UpdDt) : _lst.ThenByDescending(item => item.UpdDt);
                    break;
                default:
                    _lst = _lst.ThenByDescending(item => item.RemarkDate).ThenByDescending(item => item.RemarkTime);
                    break;
            }

            return _lst?.ToArray();
        }
        #endregion

        private SetDeptReqRoomLogRp SaveDeptReqRoomLog(DeptRoomLogModel deptRoomLog, char pActionType) {
            try {
                var _rt = new SetDeptReqRoomLogRt {
                    bActionType = pActionType,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp,
                    pDeptReqRoomLogLst = new[] { this.SetDeptReqRoomLogResult(deptRoomLog, this.UpdateUserRid.GetValueOrDefault(0), pActionType) }
                };

                return Repository.SetDeptReqRoomLog(_rt);
            } catch (Exception e) {
                return new SetDeptReqRoomLogRp { msg = e.Message };
            }
        }

        private GetDeptReqRoomLogResult SetDeptReqRoomLogResult(DeptRoomLogModel result, long pUpdBy, char pActionType) {
            return new GetDeptReqRoomLogResult {
                RowID = pActionType == 'I' ? 0 : result.RowId,
                wAgentCodeIn = result.AgentCodeIn,
                wRemark = result.Remark,
                wRemarkDt = result.RemarkDate?.Date.Add(result.RemarkTime.GetValueOrDefault()).ToString("yyyy-MM-dd HH:mm:ss"),
                wIsHighly = result.IsHighly ? 'Y' : 'N',
                wStatus = 'A',
                wCrtBy = pUpdBy,
                wCrtDt = DateTime.Now,
                wUpdBy = pUpdBy,
                wUpdDt = DateTime.Now
            };
        }

        private DeptRoomLogModel SetDeptRoomLogModel(GetDeptReqRoomLogLstResult result) {
            var _remarkDt = result.wRemarkDt.TryParse<DateTime>();

            return new DeptRoomLogModel {
                RowId = result.RowID,
                AgentCodeIn = result.wAgentCodeIn,
                Remark = result.wRemark,
                RemarkDate = _remarkDt.Date,
                RemarkTime = new TimeSpan(_remarkDt.Hour, _remarkDt.Minute, _remarkDt.Second),
                IsHighly = result.wIsHighly == 'Y',
                Status = result.wStatus == 'Y',
                UpdByDept = result.wUpdByDept,
                UpdBy = result.wUpdByName,
                UpdDt = result.wUpdDt
            };
        }

        private void SetDeptRoomLogModel(ref DeptRoomLogModel deptRoomLog, GetDeptReqRoomLogByRowIdResult result) {
            if (result != null) {
                if (deptRoomLog == null)
                    deptRoomLog = new DeptRoomLogModel();

                var _remarkDt = result.wRemarkDt.TryParse<DateTime>();

                deptRoomLog.AgentCodeIn = result.wAgentCodeIn;
                deptRoomLog.Remark = result.wRemark;
                deptRoomLog.RemarkDate = _remarkDt.Date;
                deptRoomLog.RemarkTime = new TimeSpan(_remarkDt.Hour, _remarkDt.Minute, _remarkDt.Second);
                deptRoomLog.IsHighly = result.wIsHighly == 'Y';
                deptRoomLog.Status = result.wStatus == 'Y';
                deptRoomLog.UpdByDept = result.wUpdByDept;
                deptRoomLog.UpdBy = result.wUpdByName;
                deptRoomLog.UpdDt = result.wUpdDt;
            }
        }
    }
}
