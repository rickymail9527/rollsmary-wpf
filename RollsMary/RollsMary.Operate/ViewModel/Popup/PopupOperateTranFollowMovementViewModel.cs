using GalaSoft.MvvmLight.Command;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;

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
            LoadFollowUser("");
            base.Preload();
        }
        #endregion

        #region properties


        private ObservableCollection<OperateTranFollow> _OperateTranFollowListResult;
        public ObservableCollection<OperateTranFollow> OperateTranFollowListResult {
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

        public void LoadOperateTranFollow() {

            var lis = (List<GetOperateTranFollowLstResult>)ParamIn.bData;
            List<OperateTranFollow> lstData = new List<OperateTranFollow>();
            foreach (var item in lis) {
                lstData.Add(new OperateTranFollow {
                    wRefNo = item.wRefNo,
                    wDutyLocationName = item.wDutyLocationName,
                    wDutySiteName = item.wDutySiteName,
                    wCurDateTime = item.wCurDateTime,
                    wFollowByCName = item.wFollowByCName,
                    wStatus = item.wStatus,
                    wStatusOperate = item.wStatusOperate
                });
            }
            OperateTranFollowListResult = new ObservableCollection<OperateTranFollow>(lstData);
        }

        public async void LoadFollowUser(string searchText) {

            try {
                IsBusy = true;
                var pRt = new OperateDbService.GetOpFollowStaffLstForChooseRt();
                pRt.pDutySiteCode = ((List<GetOperateTranFollowLstResult>)ParamIn.bData)[0].wDutySiteCode;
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
                IsBusy = false;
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
