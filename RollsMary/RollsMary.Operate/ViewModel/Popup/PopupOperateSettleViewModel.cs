using GalaSoft.MvvmLight.Command;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;
using System.Windows;

namespace RollsMary.Operate.ViewModel.Popup {
    /// <summary>
    /// 營運結算
    /// </summary>
    public class PopupOperateSettleViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupOperateSettleViewModel>(TypeKey);
        }

        #region private properties
        private OperateDbRepository __repositoryDb;
        #endregion

        #region Constructor
        public PopupOperateSettleViewModel() {
            __repositoryDb = new OperateDbRepository();
        }
        #endregion

        #region override
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.OPERATESETTLE;
            ModuleTitle = Lang.typeOPERATESETTLE_Core;
            TitleName = Lang.typeOPERATESETTLE_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null && ParamIn.bRt is EOperateSettleProcessRt) {
                IsVisOpDelete = ((EOperateSettleProcessRt)ParamIn.bRt).pIsAdminMode == "Y" ? Visibility.Visible : Visibility.Collapsed;
                IsVisReSettle = ((EOperateSettleProcessRt)ParamIn.bRt).pIsAdminMode == "Y" ? Visibility.Visible : Visibility.Collapsed;
            }
            base.Preload();
        }
        #endregion

        #region properties
        private string _IsCheckedOpDelete = "N";
        public string IsCheckedOpDelete {
            get { return _IsCheckedOpDelete; }
            set {
                if (_IsCheckedOpDelete != value) {
                    Set(() => IsCheckedOpDelete, ref _IsCheckedOpDelete, value);
                }
            }
        }

        private string _IsCheckedOpReSettle = "N";
        public string IsCheckedOpReSettle {
            get { return _IsCheckedOpReSettle; }
            set {
                if (_IsCheckedOpReSettle != value) {
                    Set(() => IsCheckedOpReSettle, ref _IsCheckedOpReSettle, value);
                }
            }
        }

        private Visibility _IsVisOpDelete = Visibility.Collapsed;
        public Visibility IsVisOpDelete {
            get { return _IsVisOpDelete; }
            set {
                if (_IsVisOpDelete != value) {
                    Set(() => IsVisOpDelete, ref _IsVisOpDelete, value);
                }
            }
        }

        private Visibility _IsVisReSettle = Visibility.Collapsed;
        public Visibility IsVisReSettle {
            get { return _IsVisReSettle; }
            set {
                if (_IsVisReSettle != value) {
                    Set(() => IsVisReSettle, ref _IsVisReSettle, value);
                }
            }
        }

        private System.DateTime? _SettleDate;
        public System.DateTime? SettleDate {
            get { return _SettleDate; }
            set {
                Set(() => SettleDate, ref _SettleDate, value);
            }
        }

        #endregion

        #region Command
        protected RelayCommand<object> _ConfirmCommand;
        public RelayCommand<object> ConfirmCommand {
            get {
                return _ConfirmCommand ??
                       (_ConfirmCommand =
                           new RelayCommand<object>((param) => OperateSettle(param))
                       );
            }
        }

        protected RelayCommand _CancelCommand;
        public RelayCommand CancelCommand {
            get {
                return _CancelCommand ??
                       (_CancelCommand =
                           new RelayCommand(() => PopupClose(false))
                       );
            }
        }
        #endregion

        #region function
        private void OperateSettle(object pSettleDate) {
            if (_IsCheckedOpDelete == "N" && SettleDate == null) {
                ShowMessage(DialogType.Error, Lang.global_msgErrOperateSettleDateMustBeInput);
            } else {
                CheckOperateStatusBeforeSettle();
            }
        }

        private async void CheckOperateStatusBeforeSettle() {
            CheckOperateStatusBeforeSettleRp _rp = await __repositoryDb.CheckOperateStatusBeforeSettle(new CheckOperateStatusBeforeSettleRt() { pOperateTranRID = ((EOperateSettleProcessRt)ParamIn.bRt).pOperateTranRID });
            if (_rp.msg == "OK") {
                if (_rp.Result == false || IsCheckedOpReSettle == "Y" || IsCheckedOpDelete == "Y") {
                    ((EOperateSettleProcessRt)ParamIn.bRt).pUpdBy = base.UpdateUserRid ?? 0;
                    ((EOperateSettleProcessRt)ParamIn.bRt).pIsReGen = IsCheckedOpReSettle;
                    ((EOperateSettleProcessRt)ParamIn.bRt).pIsDelete = IsCheckedOpDelete;
                    ((EOperateSettleProcessRt)ParamIn.bRt).pSettleDate = SettleDate;
                    Check_ActionCodeProcess("UPDATE", ParamIn, ViewModelCode.OPERATESETTLE);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgErrOperateStatusMustBeLeave);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case ViewModelCode.OPERATESETTLE:
                    OperateSettleSave(pParam.bRt as EOperateSettleProcessRt);
                    break;
            }
        }

        public async void OperateSettleSave(EOperateSettleProcessRt pRt) {
            pRt.pUpdBy = base.UpdateUserRid ?? 0;
            EOperateSettleProcessRp _u = await __repositoryDb.EOperateSettleProcess(pRt);
            if (_u.msg == "OK") {
                if (pRt.pIsDelete == "Y") {
                    ShowMessage(DialogType.Information, Lang.global_msgOperateSettleDeleted);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgOperateSettleSuccess);
                    //2018-06-19  結算營運 admin mode 不發SMS
                    if (((EOperateSettleProcessRt)ParamIn.bRt).pIsAdminMode != "Y") {
                        SendSMS(_u.wLst == null ? null : _u.wLst.ToList());
                        //SendSMS(pRt.age)
                    }
                }
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgErrOperateSettleFail);
            }
        }

        private void SendSMS(List<eOperateSettleProcessResult> pResult) {

            List<Share.Models.SMS.SetSMSModel> _smsModelList = new List<Share.Models.SMS.SetSMSModel>();
            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
            foreach (eOperateSettleProcessResult _rec in pResult) {
                _smsModel.wAgentCodeIn = _rec.wAgentCodeIn;
                _smsModel.SMSType = SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU;
                _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                _smsModel.ActionType = 'I';
                _smsModel.RowID = _rec.RowID;
                _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                _smsModel.pSectionNo = _rec.wLastSectionNo;
                _smsModelList.Add(_smsModel);
            }
            SendSMSOperateDb(_smsModelList);
        }
        #endregion
    }
}