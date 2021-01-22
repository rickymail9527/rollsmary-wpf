using GalaSoft.MvvmLight.Command;
using RollsMary.Foreign.ForeignService;
using RollsMary.Foreign.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Windows;

namespace RollsMary.Foreign.ViewModel.Popup {
    public class ForeignSettleViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ForeignSettleViewModel>(TypeKey);
        }

        private IForeignRepository __repository;

        public ForeignSettleViewModel(IForeignRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.FOREIGNSETTLE;

            ModuleTitle = Lang.txtForeignSettle;
            TitleName = Lang.txtForeignSettle;

            base.Set_ViewModel();
        }

        private string __DeleteSettle = "N";
        public string DeleteSettle {
            get { return __DeleteSettle; }
            set {
                if (__DeleteSettle != value) {
                    Set(() => DeleteSettle, ref __DeleteSettle, value);
                }
            }
        }

        private Visibility __IsDeleteVis = Visibility.Collapsed;
        public Visibility IsDeleteVis {
            get { return __IsDeleteVis; }
            set {
                if (__IsDeleteVis != value) {
                    Set(() => IsDeleteVis, ref __IsDeleteVis, value);
                }
            }
        }

        public override void Preload() {

            if (((SetForeignSettleRt)ParamIn.bRt).pIsAdminMode) {
                IsDeleteVis = Visibility.Visible;
            }

            base.Preload();
        }

        #region Command
        protected RelayCommand<object> __SubmitCommand;
        public RelayCommand<object> SubmitCommand {
            get {
                return __SubmitCommand ??
                       (__SubmitCommand =
                           new RelayCommand<object>((param) => Check_Settle(param))
                       );
            }
        }

        protected RelayCommand __CancelCommand;
        public RelayCommand CancelCommand {
            get {
                return __CancelCommand ??
                       (__CancelCommand =
                           new RelayCommand(() => PopupClose(false))
                       );
            }
        }

        #endregion

        #region Function

        private void Check_Settle(object pSettleDate) {
            if (pSettleDate != null) {
                ((SetForeignSettleRt)ParamIn.bRt).pSettleDate = (DateTime)pSettleDate;
            }

            if (DeleteSettle == "Y") {
                ((SetForeignSettleRt)ParamIn.bRt).pIsDelete = "Y";
            }

            Check_ActionCodeProcess("UPDATE", ParamIn, ViewModelCode.FOREIGNSETTLE);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            ((SetForeignSettleRt)pParam.bRt).pUpdBy = UpdateUserRid ?? 0;

            switch (pFunctionCd) {
                case ViewModelCode.FOREIGNSETTLE:

                    SetForeignSettleRp _u = __repository.SetForeignSettle((SetForeignSettleRt)pParam.bRt);
                    if (_u.ErrCode == 0) {
                        //SendSMS(_u.wLst.ToList());

                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        Run_CloseCommand(PopupResultType.Success);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + _u.ErrCode);
                    }

                    break;
            }
        }

        //private void SendSMS(List<SetForeignSettleResult> pResult) {
        //    List<object> _smsResultList = new List<object>();
        //    List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

        //    foreach (SetForeignSettleResult _tmp in pResult) {
        //        Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
        //        _smsModel.wAgentCodeIn = _tmp.wAgentCodeIn;
        //        _smsModel.SMSType = SMSTemplateType.SMS_FOREIGN_SETTLE_CU;
        //        _smsModel.MainCompNo = LoginInfo.wCompNo;
        //        _smsModel.ActionType = 'I';
        //        _smsModel.RowID = _tmp.RowID ?? 0;
        //        _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
        //        smsModelList.Add(_smsModel);
        //    }
        //    _smsResultList = BaseSetSMS(smsModelList);
        //}
        #endregion



    }

}