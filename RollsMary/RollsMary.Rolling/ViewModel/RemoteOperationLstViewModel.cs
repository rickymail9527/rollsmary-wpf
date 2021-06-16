using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Rolling.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.OptionItem;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;
using System.Windows.Media;

namespace RollsMary.Rolling.ViewModel {

    public class RemoteOperationLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RemoteOperationLstViewModel>(TypeKey);
        }

        #region private properties
        private RollingRepository _repository = new RollingRepository();

        private object __currOperation = null;

        private bool __isPerformingAction = false;
        private string __updByActionCode = string.Empty;

        private SolidColorBrush __colorChipTranBDesc = new SolidColorBrush(Color.FromArgb(255, 255, 255, 102));
        private SolidColorBrush __colorStoreMarkerDesc = new SolidColorBrush(Color.FromArgb(255, 255, 204, 51));
        private SolidColorBrush __colorPayDesc = new SolidColorBrush(Color.FromArgb(255, 204, 255, 0));
        #endregion private properties

        public RemoteOperationLstViewModel() {
            BgClrStoreMarkerDesc = __colorStoreMarkerDesc;
            BgClrChipTranBDesc = __colorChipTranBDesc;
            BgClrPayDesc = __colorPayDesc;

            ReloadData();
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.REMOTEOPERATIONLST;
            //@@ModuleTitle = Lang.RemoteOperation;

            TitleName = Lang.RemoteOperation;

            base.Set_ViewModel();
        }

        public override void Preload() {
            base.Preload();
            Set_CommandEnable(CommandLst.AddCommand, false);
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetRemoteOperationResult>(pListView);
        //}

        #region getter and setter
        public Brush BgClrStoreMarkerDesc { get; set; }
        public Brush BgClrChipTranBDesc { get; set; }
        public Brush BgClrPayDesc { get; set; }

        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private ObservableCollection<GetRemoteOperationResult> _GetRemoteOperationLst;
        public ObservableCollection<GetRemoteOperationResult> GetRemoteOperationLst {
            get { return _GetRemoteOperationLst; }
            set { Set(() => GetRemoteOperationLst, ref _GetRemoteOperationLst, value); }
        }

        private ICommand _ApproveCommand;
        public ICommand ApproveCommand {
            get {
                if (_ApproveCommand == null) {
                    _ApproveCommand = new RelayCommand<object>(OnApproveCommand);
                }
                return _ApproveCommand;
            }
        }

        private ICommand _RejectCommand;
        public ICommand RejectCommand {
            get {
                if (_RejectCommand == null) {
                    _RejectCommand = new RelayCommand<object>(OnRejectCommand);
                }
                return _RejectCommand;
            }
        }

        public string Name { get; set; }

        #endregion

        #region funtion
        private void ActionSubmited(object sender, EventArgs e) {

        }

        private async void ReloadData() {
            IsBusy = true;
            try {
                var rt = new GetRemoteRollingLstRt() {
                    wCompNo = LoginInfo.wCompNo,
                    bPageNum = UcPagerVM.PageNum,
                    bPageSize = UcPagerVM.PageSize
                };
                var rp = await _repository.GetRemoteOperationLst(rt);
                if (rp.msg == "OK") {
                    if (rp.wRecordCount > 0) {
                        GetRemoteOperationLst = new ObservableCollection<GetRemoteOperationResult>(rp.m_lst);
                        UcPagerVM.RecordCount = GetRemoteOperationLst.Select(s => s.wCnt).FirstOrDefault();
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (GetRemoteOperationLst != null) {
                            GetRemoteOperationLst.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, rp.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    ReloadData();
                    break;
            }
        }

        private void OnApproveCommand(object para) {
            if (__isPerformingAction) {
                ShowMessage(DialogType.Error, Lang.msgPlsWaitUntilPerviousActionEnded);
                return;
            }

            string _currType = "";


            if (para is GetRemoteOperationResult) {
                __currOperation = para;
                _currType = (para as GetRemoteOperationResult).wType;
                this.Name = (_currType == ENUM_REMOTE_OPERATION_TYPE.ROLL.ToString() ||
                                _currType == ENUM_REMOTE_OPERATION_TYPE.ROLL_C.ToString()) ? "eRollTranLst"
                                : (_currType == ENUM_REMOTE_OPERATION_TYPE.CHIP_B.ToString()) ? "eChipTranDtl"
                                : (_currType == ENUM_REMOTE_OPERATION_TYPE.STORE_M.ToString()) ? "eChipTranDtl"
                                : (_currType == ENUM_REMOTE_OPERATION_TYPE.COMM.ToString()) ? "eSettleTranLst"
                                : "";
            }

            if (String.IsNullOrEmpty(this.Name)) {
                ShowMessage(DialogType.Information, Lang.msgInvalidData);
                return;
            }
            Check_ActionCodeProcess(ActionType.INSERT.ToString(), new ModelBase() { bData = null, bActionType = ActionType.INSERT });
            IsBusy = true;
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            IsBusy = false;
            if (pActionType == ActionType.INSERT.ToString()) {
                if (__currOperation is GetRemoteOperationResult) {
                    GetRemoteOperationResult _rdd = __currOperation as GetRemoteOperationResult;

                    if (_rdd.wType == ENUM_REMOTE_OPERATION_TYPE.ROLL.ToString() ||
                        _rdd.wType == ENUM_REMOTE_OPERATION_TYPE.ROLL_C.ToString()) {
                        if (MessageBox.Show(_rdd.wIsAddCaptial ? Lang.msgAskConfirmRollCompleted : Lang.msgAskConfirmPerformRollingAction, Lang.msgAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                            return;
                        }
                        //_rdd.wActionCode = tbUpdByActionCode.Password;

                        if (_rdd.wIsIVR) {
                            LoginInfo.wIVRAgentCodeIn = _rdd.wAgentCodeIn;
                            if (!String.IsNullOrEmpty(_rdd.wAuthPerson))
                                LoginInfo.wIVRAgentCodeIn_AuthPerson = _rdd.wAuthPerson;
                            LoginInfo.wIVRUpdDt = DateTime.UtcNow.AddHours(8);
                        }

                        if (_rdd.wIsAddCaptial) {
                            //InvokeOperation _io = _wcf.ActionRemoteOperation(_rdd.RowID, pUpdateUserRid, "T");
                            //_io.Completed += _action_io_Completed;
                            var _rt1 = new SetActionRemoteOperationRt() {
                                wRowID = _rdd.RowID,
                                wStatus = 'T',
                                wUpdateUserRid = base.UpdateUserRid ?? -1
                            };
                            SetActionRemoteOperation(_rt1);
                        } else {
                            if (_rdd.wIsNeededAddCapital) {
                                ShowMessage(DialogType.Information, Lang.msgNeedAddCapitalBeforeRolling);
                                return;
                            }
                            //InvokeOperation _io = _wcf.ActionRemoteRolling(_rdd, pUpdateUserRid);
                            //_io.Completed += _roll_io_Completed;
                            var _rt2 = new GetActionRemoteRollingRt() {
                                wActionUser = _rdd.wActionUser,
                                wAgentCode = _rdd.wAgentCode,
                                wAgentCodeIn = _rdd.wAgentCodeIn,
                                wCapitalAmt = _rdd.wCapitalAmt,
                                wCardCode = _rdd.wCardCode,
                                wCashAmt = _rdd.wCashAmt,
                                wChipAgentCode = _rdd.wChipAgentCode,
                                wChipAmt = _rdd.wChipAmt,
                                wCIOUAmt = _rdd.wCIOUAmt,
                                wCompNo = _rdd.wCompNo,
                                wIOUAmt = _rdd.wIOUAmt,
                                wIOURefNo = _rdd.wIOURefNo,
                                wIsAddCaptial = _rdd.wIsAddCaptial,
                                wIsCustomer = _rdd.wIsCustomer,
                                wIsIVR = _rdd.wIsIVR,
                                wIsPending = false,
                                wMarkerAmt = _rdd.wMarkerAmt,
                                wRollAmt = _rdd.wRollAmt,
                                wRowID = _rdd.RowID,
                                wStoreMarkerAmt = _rdd.wStoreMarkerAmt,
                                wTableCodeIn = _rdd.wTableCodeIn,
                                wUpdateUserRid = base.UpdateUserRid ?? -1
                            };
                            ActionRemoteRolling(_rt2);
                        }
                    } else if (_rdd.wType == ENUM_REMOTE_OPERATION_TYPE.CHIP_B.ToString()) {
                        if (MessageBox.Show(Lang.msgAskConfirmChipTranB, Lang.msgAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                            return;
                        }
                        //InvokeOperation _io = _wcf.ActionRemoteOperation(_rdd.RowID, pUpdateUserRid, "T");
                        //_io.Completed += _action_io_Completed;
                        var _rt3 = new SetActionRemoteOperationRt() {
                            wRowID = _rdd.RowID,
                            wStatus = 'T',
                            wUpdateUserRid = base.UpdateUserRid ?? -1
                        };
                        SetActionRemoteOperation(_rt3);
                    } else if (_rdd.wType == ENUM_REMOTE_OPERATION_TYPE.STORE_M.ToString()) {
                        if (MessageBox.Show(Lang.msgAskConfirmStoreMarker, Lang.msgAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                            return;
                        }
                        //InvokeOperation _io = _wcf.ActionRemoteOperation(_rdd.RowID, pUpdateUserRid, "T");
                        //_io.Completed += _action_io_Completed;
                        var _rt4 = new SetActionRemoteOperationRt() {
                            wRowID = _rdd.RowID,
                            wStatus = 'T',
                            wUpdateUserRid = base.UpdateUserRid ?? -1
                        };
                        SetActionRemoteOperation(_rt4);
                    }
                }
            } else if (pActionType == ActionType.EDIT.ToString()) {
                if (__currOperation is GetRemoteOperationResult) {
                    var _rdd = __currOperation as GetRemoteOperationResult;
                    if (MessageBox.Show(Lang.msgAskRejectRoll, Lang.msgAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                        return;
                    }
                    var _rt5 = new SetActionRemoteOperationRt() {
                        wRowID = _rdd.RowID,
                        wStatus = 'T',
                        wUpdateUserRid = base.UpdateUserRid ?? -1
                    };
                    SetActionRemoteOperation(_rt5);
                }
            } else if (pActionType == ActionType.PRINT.ToString()) {
            } else if (pActionType == ActionType.DELETE.ToString()) {
            }

            __updByActionCode = string.Empty;
        }

        private async void SetActionRemoteOperation(SetActionRemoteOperationRt rt) {
            __isPerformingAction = true;
            var rp = await _repository.SetActionRemoteOperation(rt);
            __isPerformingAction = false;
            if (rp.msg == "OK") {
                ReloadData();
            } else {
                ShowMessage(DialogType.Error, rp.msg);
            }
        }

        private void OnRejectCommand(object par) {
            if (__isPerformingAction) {
                ShowMessage(DialogType.Information, Lang.msgPlsWaitUntilPerviousActionEnded);
                return;
            }


            string _currType = "";



            if (par is GetRemoteOperationResult) {
                __currOperation = par;
                _currType = (par as GetRemoteOperationResult).wType;
                this.Name = (_currType == ENUM_REMOTE_OPERATION_TYPE.ROLL.ToString() ||
                                _currType == ENUM_REMOTE_OPERATION_TYPE.ROLL_C.ToString()) ? "eRollTranLst"
                                : (_currType == ENUM_REMOTE_OPERATION_TYPE.CHIP_B.ToString()) ? "eChipTranDtl"
                                : (_currType == ENUM_REMOTE_OPERATION_TYPE.STORE_M.ToString()) ? "eChipTranDtl"
                                : (_currType == ENUM_REMOTE_OPERATION_TYPE.COMM.ToString()) ? "eSettleTranLst"
                                : "";
            }

            if (String.IsNullOrEmpty(this.Name)) {
                ShowMessage(DialogType.Error, Lang.msgInvalidData);
                return;
            }

            //AcsShared.CheckBeforeProcess(this, _updByActionCode, AcsPageAction.Edit);
            Check_ActionCodeProcess(ActionType.EDIT.ToString(), new ModelBase() { bActionType = ActionType.EDIT });
            //AcsUtils.Busy(Lang.msgInfoPlsWait);
            IsBusy = true;
        }

        private async void ActionRemoteRolling(GetActionRemoteRollingRt pRt) {
            __isPerformingAction = true;
            var _rp = await _repository.GetActionRemoteRolling(pRt);
            __isPerformingAction = false;
            if (_rp.msg == "OK") {
                if (_rp.m_result == null) {
                    ShowMessage(DialogType.Information, Lang.txtNoData);
                    return;
                }
                var pParam = new ModelBase() { bData = _rp.m_result, bActionType = ActionType.UPDATE };
                CreatePopup(typeof(RollingView).Module.Name, typeof(RollingView).FullName, "", pParam, true, ActionType.EDIT, false);
                ReloadData();
            } else {
                ShowMessage(DialogType.Error, _rp.msg);
            }
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            base.Run_SearchCommand();
            Check_ActionCodeProcess(ActionType.SEARCH.ToString(), new ModelBase() { }, ViewModelCode.REMOTEOPERATIONLST);
        }


        #endregion
    }
}
