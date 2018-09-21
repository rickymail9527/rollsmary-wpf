using GalaSoft.MvvmLight.Command;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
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

            Run_CloseCommand(PopupResultType.Success);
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
    }

    public class OperateTranFollow {
        public string wRefNo { get; set; }
        public string wDutyLocationName { get; set; }
        public string wDutySiteName { get; set; }
        public DateTime wCurDateTime { get; set; }
        public string wStatus { get; set; }
        public string wFollowByCName { get; set; }
        public string wStatusOperate { get; set; }
    }
}
