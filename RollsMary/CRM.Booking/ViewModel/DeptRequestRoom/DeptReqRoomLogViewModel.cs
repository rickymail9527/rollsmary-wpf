using CRM.Booking.BookingService;
using CRM.Booking.Helper.OptionLst;
using CRM.Booking.Model.DeptRequestRoom;
using CRM.Booking.Service;
using GalaSoft.MvvmLight.Command;
using Newtonsoft.Json;
using RollsMary.Base.ViewModel;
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
using System.Windows.Input;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public class DeptReqRoomLogViewModel : MvvmObserver {
        private string __agentCodeIn;
        private BackgroundWorker __bgWorker;
        private IBookingRepository __repositoty;
        private DeptRoomLogModel __editDeptRoomLog;
        private List<DeptRoomLogModel> __editdeptRoomLogHistory = new List<DeptRoomLogModel>();

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst ?? (__statusLst = new ObservableCollection<Option>()); }
        }

        private ObservableCollection<DeptRoomLogModel> __deptRoomLogLst;
        public ObservableCollection<DeptRoomLogModel> DeptRoomLogLst {
            get { return __deptRoomLogLst ?? (__deptRoomLogLst = new ObservableCollection<DeptRoomLogModel>()); }
        }

        private ObservableCollection<GetDeptRequestRoomLstByAgentCodeResult> __roomRequestLst;
        public ObservableCollection<GetDeptRequestRoomLstByAgentCodeResult> RoomRequestLst {
            get { return __roomRequestLst ?? (__roomRequestLst = new ObservableCollection<GetDeptRequestRoomLstByAgentCodeResult>()); }
        }

        #region
        // 允許搜索
        public bool IsSearchEnabled => this.CheckCommand_Enable(CommandLst.SearchCommand);
        // 允許添加訂房
        public bool IsAddEnabled => this.CheckCommand_Enable(CommandLst.AddCommand);
        // 允許保存訂房
        public Visibility IsSaveEnabled => this.CheckCommand_Enable(CommandLst.SaveCommand) ? Visibility.Visible : Visibility.Hidden;
        // 允許刪除訂房
        public Visibility IsDeleteEnabled => this.CheckCommand_Enable(CommandLst.DelCommand) ? Visibility.Visible : Visibility.Hidden;
        #endregion

        #region ICOMMAND
        public ICommand DeptRoomSearchCommand => this.Binding_RelayCommand(CommandLst.SearchCommand);

        public ICommand DeptRoomLogSaveCommand => this.Binding_RelayCommand(CommandLst.SaveCommand);

        public ICommand DeptRoomLogDeleteCommand => this.Binding_RelayCommand(CommandLst.DelCommand);

        public ICommand ReqRoomFollowSortCommand => new RelayCommand<object>(param => this.SortReqRoomFollow(param));
        #endregion

        #region CONSTRUCTOR
        public DeptReqRoomLogViewModel() {
            this.__repositoty = new BookingRepository();
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            this.FunctionCd = "DEPTREQUESTROOM_LOG";

            base.Set_ViewModel();
        }

        public override bool Before_SaveCommand() {
            var _deptRoomLog = this.__editDeptRoomLog;
            var message = string.Empty;
            if (!ValidatorUtil.IsValid(_deptRoomLog, out message)) {
                var propertyValue = typeof(Lang).GetProperty(message).GetValue(null, null);

                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, propertyValue == null ? message : propertyValue));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public async override void Run_SaveCommand() {
            // 定義臨時變量，防止異常保存，其他操作把__editDeptRoomLog清空了
            var _deptRoomLog = this.__editDeptRoomLog;
            if (_deptRoomLog?.IsBusy == false) {
                _deptRoomLog.IsBusy = true;
                var _actionType = _deptRoomLog.RowId > 0 ? 'U' : 'I';
                var _rp = await Task.Run(() => this.SaveDeptReqRoomLog(_deptRoomLog, _actionType));
                if (_rp?.msg == "OK") {
                    var RowId = _rp.RowID;
                    if (RowId > 0) {
                        _deptRoomLog.RowId = RowId;
                        _deptRoomLog.IsEdit = false;

                        // 刪除Edit Record History（Edit時才會有History, New時沒有）
                        this.__editdeptRoomLogHistory.Remove(item => item.RowId == _deptRoomLog.RowId);

                        this.LoadData(_deptRoomLog, RowId);
                    }
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }

                _deptRoomLog.IsBusy = false;
            }
        }

        public override bool Before_DelCommand() {
            if (this.__editDeptRoomLog?.RowId <= 0) {
                this.DeptRoomLogLst.Remove(this.__editDeptRoomLog);

                return false;
            }

            return base.Before_DelCommand();
        }

        public async override void Run_DelCommand() {
            // 定義臨時變量，防止異常保存，其他操作把__editDeptRoomLog清空了
            var _deptRoomLog = this.__editDeptRoomLog;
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

        public override bool Before_SearchCommand() {
            if (string.IsNullOrWhiteSpace(this.__agentCodeIn)) {
                ShowMessage(DialogType.Error, string.Format(Lang.msgNullEmptyOrWhiteSpaceError, Lang.txtAgentCodeInTitle));

                return false;
            }

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            this.LoadData(this.__agentCodeIn);
        }
        #endregion

        #region EVENT FUNCTIONS
        public void OnLoaded(object sender, RoutedEventArgs e) {
            this.StatusLst.Clear();
            this.StatusLst.AddRange(RequestRoomStatusLst.Get());
        }

        public void Search(string agentCodeIn) {
            if (!this.IsSearchEnabled) {
                ShowMessage(DialogType.Caution, Lang.global_msgUNAUTHORIZED);
            } else {
                this.__agentCodeIn = agentCodeIn;
            }
        }


        public void CreateDeptRoomLog(string agentCodeIn) {
            if (string.IsNullOrWhiteSpace(agentCodeIn)) {
                ShowMessage(DialogType.Error, string.Format(Lang.msgNullEmptyOrWhiteSpaceError, Lang.txtAgentCodeInTitle));
            } else {
                this.DeptRoomLogLst.Insert(0, new DeptRoomLogModel { IsEdit = true, AgentCodeIn = agentCodeIn });
            }
        }

        public void SaveDeptRoomLog(DeptRoomLogModel deptRoomlog) {
            this.__editDeptRoomLog = deptRoomlog;
        }

        public void EditDeptRoomLog(DeptRoomLogModel deptRoomlog) {
            if (deptRoomlog?.IsEditabled == true) {
                deptRoomlog.IsEdit = true;

                var copyDeptRoomLog = new DeptRoomLogModel();
                RollsMary.Share.Utils.CopyClassProperties(deptRoomlog, ref copyDeptRoomLog);
                this.__editdeptRoomLogHistory.Add(copyDeptRoomLog);

            }
        }

        public void DeleteDeptRoomLog(DeptRoomLogModel deptRoomlog) {
            this.__editDeptRoomLog = deptRoomlog;
        }

        public void CancelEditDeptRoomLog(DeptRoomLogModel deptRoomlog) {
            if (deptRoomlog == null) {

            } else if (deptRoomlog.RowId <= 0) {
                this.DeptRoomLogLst.Remove(deptRoomlog);
            } else {
                // 恢復顯示舊數據
                var historyDeptRoomlog = this.__editdeptRoomLogHistory.FirstOrDefault(item => item.RowId == deptRoomlog.RowId);
                if (historyDeptRoomlog != null) {
                    string oldValue = JsonConvert.SerializeObject(historyDeptRoomlog);
                    string newValue = JsonConvert.SerializeObject(deptRoomlog);
                    bool isCancelled = oldValue == newValue ? true : MessageBox.Show(Lang.msgConfirmSaveOrNotBeforeExit, Lang.global_txtAskConfirm, MessageBoxButton.YesNo) != MessageBoxResult.Yes;

                    if (isCancelled) {
                        RollsMary.Share.Utils.CopyClassProperties(historyDeptRoomlog, ref deptRoomlog);
                        this.__editdeptRoomLogHistory.Remove(item => item.RowId == historyDeptRoomlog.RowId);

                        deptRoomlog.IsEdit = false;
                    } else {
                        this.SaveDeptRoomLog(deptRoomlog);
                        this.DeptRoomLogSaveCommand.Execute(deptRoomlog);
                    }
                }
            }
        }


        #endregion

        #region LOADDATA
        private async void LoadData(DeptRoomLogModel deptRoomLog, long deptRoomLogRid) {
            var _rp = await Task.Run(() => this.LoadDeptReqRoomLogByRowId(deptRoomLogRid));
            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    this.SetDeptRoomLogModel(ref deptRoomLog, _rp.wLst.First());
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, _rp.msg);
            }
        }

        private GetDeptReqRoomLogByRowIdRp LoadDeptReqRoomLogByRowId(long deptRoomLogRid) {
            try {
                var _rt = new GetDeptReqRoomLogByRowIdRt {
                    pRowId = deptRoomLogRid,
                    bIp = LoginInfo.wCurrentIp
                };

                return deptRoomLogRid <= 0 ? null : this.__repositoty.GetDeptReqRoomLogByRowId(_rt);
            } catch (Exception e) {
                return new GetDeptReqRoomLogByRowIdRp { msg = e.Message };
            }
        }

        private void LoadData(string agentCodeIn) {
            this.IsBusy = true;

            GetDeptReqRoomLogLstRp _logRp = null;
            GetDeptRequestRoomLstByAgentCodeRp _roomRp = null;

            this.__bgWorker?.CancelAsync();
            this.__bgWorker = BgWorker.DoWork(
                () => Parallel.Invoke(
                    () => _logRp = this.LoadDeptReqRoomLog(agentCodeIn, 1, 100),
                    () => _roomRp = this.LoadDeptRequestRoomLst(agentCodeIn, 1, 100)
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

                return string.IsNullOrWhiteSpace(pAgentCodeIn) ? null : this.__repositoty.GetDeptReqRoomLogLst(_rt);
            } catch (Exception e) {
                return new GetDeptReqRoomLogLstRp { msg = e.Message };
            }
        }

        private void LoadDeptReqRoomLogCallback(GetDeptReqRoomLogLstRp _rp) {
            this.DeptRoomLogLst.Clear();

            if (_rp?.msg == "OK") {
                this.DeptRoomLogLst.AddRange(_rp.wLst?.Select(item => this.SetDeptRoomLogModel(item)));
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, _rp.msg);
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

                return string.IsNullOrWhiteSpace(pAgentCodeIn) ? null : this.__repositoty.GetDeptRequestRoomLstByAgentCode(_rt);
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
        #endregion

        private SetDeptReqRoomLogRp SaveDeptReqRoomLog(DeptRoomLogModel deptRoomLog, char pActionType) {
            try {
                var _rt = new SetDeptReqRoomLogRt {
                    bActionType = pActionType,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp,
                    pDeptReqRoomLogLst = new[] { this.SetDeptReqRoomLogResult(deptRoomLog, this.UpdateUserRid.GetValueOrDefault(0), pActionType) }
                };

                return this.__repositoty.SetDeptReqRoomLog(_rt);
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
                Status = result.wStatus == 'Y',
                UpdByDept = result.wUpdByDept,
                UpdBy = result.wUpdByName,
                UpdDt = result.wUpdDt
            };
        }

        private void SetDeptRoomLogModel(ref DeptRoomLogModel deptRoomLog, GetDeptReqRoomLogByRowIdResult result) {
            if (result != null) {
                var _remarkDt = result.wRemarkDt.TryParse<DateTime>();

                if (deptRoomLog == null)
                    deptRoomLog = new DeptRoomLogModel();

                deptRoomLog.AgentCodeIn = result.wAgentCodeIn;
                deptRoomLog.Remark = result.wRemark;
                deptRoomLog.RemarkDate = _remarkDt.Date;
                deptRoomLog.RemarkTime = new TimeSpan(_remarkDt.Hour, _remarkDt.Minute, _remarkDt.Second);
                deptRoomLog.Status = result.wStatus == 'Y';
                deptRoomLog.UpdByDept = result.wUpdByDept;
                deptRoomLog.UpdBy = result.wUpdByName;
                deptRoomLog.UpdDt = result.wUpdDt;
            }
        }
    }
}
