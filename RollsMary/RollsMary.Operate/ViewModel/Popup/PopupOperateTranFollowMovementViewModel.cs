using GalaSoft.MvvmLight.Command;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Operate.ViewModel.Popup {
    public class PopupOperateTranFollowMovementViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupFollowStaffViewModel>(TypeKey);
        }

        #region private properties
        private OperateDbRepository __repositoryDb;
        #endregion

        #region Constructor
        public PopupOperateTranFollowMovementViewModel() {
            __repositoryDb = new OperateDbRepository();
        }
        #endregion

        #region override
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPOPERATETRANFOLLOWMOVEMENT;
            ModuleTitle = "";
            TitleName = "";

            base.Set_ViewModel();
        }

        public override void Preload() {
            //TranNo = ParamIn.bRefNo;
            LoadOperateTranFollow();
            base.Preload();
        }
        #endregion

        #region properties


        private ObservableCollection<GetOperateTranFollowByRefNoResult> _OperateTranFollowListResult;
        public ObservableCollection<GetOperateTranFollowByRefNoResult> OperateTranFollowListResult {
            get {
                return _OperateTranFollowListResult;
            }
            set {
                Set(() => OperateTranFollowListResult, ref _OperateTranFollowListResult, value);
            }
        }

        private ObservableCollection<GetOpFollowStaffLstForChooseResult> _FollowUserList;
        public ObservableCollection<GetOpFollowStaffLstForChooseResult> FollowUserList {
            get {
                return _FollowUserList;
            }
            set {
                Set(() => FollowUserList, ref _FollowUserList, value);
            }
        }

        private GetOpFollowStaffLstForChooseResult _FollowUser;
        public GetOpFollowStaffLstForChooseResult FollowUser {
            get {
                return _FollowUser;
            }
            set {
                Set(() => FollowUser, ref _FollowUser, value);
            }
        }

        #endregion
        #region Command

        private RelayCommand<object> __popPageCommand;

        public RelayCommand<object> PopPageCommand {
            get {
                return __popPageCommand ??
                       (__popPageCommand =
                           new RelayCommand<object>(OnPopPageCommand, item => !IsBusy)
                       );
            }
        }

        protected RelayCommand<object> _CancelCommand;
        public RelayCommand<object> CancelCommand {
            get {
                return _CancelCommand ??
                       (_CancelCommand =
                           new RelayCommand<object>((param) => OnCancelCommand(param))
                       );
            }
        }

        protected RelayCommand<object> _ConfirmCommand;
        public RelayCommand<object> ConfirmCommand {
            get {
                return _ConfirmCommand ??
                       (_ConfirmCommand =
                           new RelayCommand<object>((param) => OnConfirmCommand(param))
                       );
            }
        }

        protected RelayCommand<object> _SerachDataCommand;
        public RelayCommand<object> SerachDataCommand {
            get {
                return _SerachDataCommand ??
                       (_SerachDataCommand =
                           new RelayCommand<object>((param) => OnSerachDataCommand(param))
                       );
            }
        }
        #endregion

        private void OnPopPageCommand(object pItem) {
            string tranNo = (string)pItem;
            CreatePopupCustom(typeof(View.Popup.PopupOperateTranFollowDtlView), this.FunctionCd, new ModelBase() { bRefNo = tranNo },
                              false, ActionType.NONE, true, true, false);
        }
        private void OnSerachDataCommand(object param) {
            LoadFollowUser((string)param);
        }
        private void OnCancelCommand(object param) {
            Run_CloseCommand(PopupResultType.Cancel);
        }
        private void OnConfirmCommand(object param) {
            Run_Base_Command(CommandLst.SaveCommand);
        }


        public override bool Before_SaveCommand() {
            if (FollowUser == null) {
                ShowMessage(DialogType.Warning, Lang.msgChooseFollowBy);
                return false;
            }
            return base.Before_SaveCommand();
        }
        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case "":
                    //OperateSettleSave(pParam.bRt as EOperateSettleProcessRt);
                    break;
            }
        }

        public async void LoadOperateTranFollow() {
            var lis = (List<string>)ParamIn.bData;
            try {
                IsBusy = true;
                var pRt = new OperateDbService.GetOperateTranFollowByRefNoRt();
                pRt.pRefNoLst = lis.Select(s => new TranFollowByRefNo { wRefNo = s }).ToArray();
                var _rp = await __repositoryDb.GetOperateTranFollowByRefNo(pRt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        OperateTranFollowListResult = new ObservableCollection<GetOperateTranFollowByRefNoResult>(_rp.wLst);
                        LoadFollowUser("");
                    } else {
                        OperateTranFollowListResult = new ObservableCollection<GetOperateTranFollowByRefNoResult>();
                    }
                } else {
                    ShowMessage(DialogType.Warning, _rp.msg);
                }
            } catch (Exception) {
                throw;
            } finally {
                IsBusy = false;
            }
        }

        public async void LoadFollowUser(string searchText) {
            if (OperateTranFollowListResult == null || OperateTranFollowListResult.Count == 0) {
                return;
            }
            try {
                IsBusy2 = true;
                var pRt = new OperateDbService.GetOpFollowStaffLstForChooseRt();
                pRt.pDutySiteCode = OperateTranFollowListResult[0].wDutySiteCode;
                pRt.pDate = DateTime.UtcNow.AddHours(8);
                pRt.pSearchText = searchText;
                var _rp = await __repositoryDb.GetOpFollowStaffLstForChoose(pRt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        FollowUserList = new ObservableCollection<GetOpFollowStaffLstForChooseResult>(_rp.wLst);
                    } else {
                        FollowUserList = new ObservableCollection<GetOpFollowStaffLstForChooseResult>();
                    }
                }
            } catch (Exception) {
                throw;
            } finally {
                IsBusy2 = false;
            }
        }

        public void SaveData() {
            var rt = new SetProcessOperateTranFollowMovementRt();
            rt.pReturnResultSet = 'N';
            rt.pOpTranFollowMovementLst = new OpTranFollowMovement[1] { new OpTranFollowMovement() {
                RowID = -1,
                wCurDateTime = DateTime.UtcNow.AddHours(8),
                wDutyLocation = OperateTranFollowListResult[0].wDutyLocation,
                wDutySiteCode = OperateTranFollowListResult[0].wDutySiteCode,
                wOpFollowStaffRID = FollowUser.RowID,
                wOpFollowStaffRID_Org = OperateTranFollowListResult[0].wCurFollowStaffRid,
                wStatus = "I",
                wUpdDt = DateTime.UtcNow.AddHours(8),
                wUpdBy =  base.UpdateUserRid ?? 0,
                RecordState = 'I'
            } };

            var dtlLst = new List<OpTranFollowMovementDtl>();
            foreach (var item in OperateTranFollowListResult) {
                dtlLst.Add(new OpTranFollowMovementDtl() {
                    RowID = -1,
                    wOperateTranFollowMovementRid = -1,
                    wCurDateTime = rt.pOpTranFollowMovementLst[0].wCurDateTime,
                    wOperateTranFollowRid = item.RowID,
                    wStatus = "A",
                    wUpdDt = rt.pOpTranFollowMovementLst[0].wUpdDt,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    RecordState = 'I'
                });
            }
            rt.pOpTranFollowMovementDtlLst = dtlLst.ToArray();
            var _rp = __repositoryDb.SetProcessOperateTranFollowMovement(rt);
            if (_rp.msg == "OK") {
                ShowMessage(DialogType.Warning, Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Warning, _rp.msg);
            }
        }
    }
}
