using CRM.Marketing.Model;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Models.SMS;
using RollsMary.Share.Resources;
using RollsMary.SMS.ViewModel;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace CRM.Marketing.ViewModel {

    public class PromotionSMSAgentPreviewViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PromotionSMSAgentPreviewViewModel>(TypeKey);
            /**************************************************************/
        }

        #region Private Property
        private DataList<PromotionSMSAgentLstResultHolder> __promotionSMSAgentDataHolder;
        #endregion Private Property

        #region Public Property
        public DataList<PromotionSMSAgentLstResultHolder> PromotionSMSAgentDataHolder {
            get { return __promotionSMSAgentDataHolder; }
            set { Set(() => PromotionSMSAgentDataHolder, ref __promotionSMSAgentDataHolder, value); }
        }
        #endregion Public Property

        #region Command
        private ICommand __cancelCommand;
        private ICommand __sendCommand;

        public ICommand CancelCommand {
            get {
                if (__cancelCommand == null) {
                    __cancelCommand = new RelayCommand(OnCancelCommand);
                }
                return __cancelCommand;
            }
        }

        public ICommand SendCommand {
            get {
                if (__sendCommand == null) {
                    __sendCommand = new RelayCommand(OnSendCommand);
                }
                return __sendCommand;
            }
        }

        private void OnCancelCommand() {
            base.PopupClose();
        }

        private void OnSendCommand() {
            HoldData();
        }
        #endregion Command

        #region Function
        public override void Preload() {
            PromotionSMSAgentDataHolder = ParamIn.bData as DataList<PromotionSMSAgentLstResultHolder>;
            base.Preload();
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PROMOTIONSMSAGENTPREVIEW;
            ModuleTitle = "PROMOTIONSMSAGENTPREVIEW";
            this.TitleName = Lang.typeCRM_PromotionSMSAgentPreview_Core;
            base.Set_ViewModel();
        }
        #endregion Function

        #region SMS
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            SendSMS();
        }

        private void HoldData() {
            IsBusy = true;
            Check_ActionCodeProcess("UPDATE", new ModelBase() { });
            IsBusy = false;
        }

        private async void SendSMS() {
            string _smsStatus = "Q";
            long? _upDateUserRid = base.UpdateUserRid ?? 0;
            string _langStr = "HKG";
            eSMSTelDtl _agentTel = new eSMSTelDtl();
            List<eSMSExten> _eSMSLst = new List<eSMSExten>();
            List<eSMSMessage> _smsMsgLst = new List<eSMSMessage>();
            List<eSMSTelDtl> _eSMSTelDtlLst = new List<eSMSTelDtl>();

            foreach (PromotionSMSAgentLstResultHolder _item in PromotionSMSAgentDataHolder) {
                if (_item.wSMSTel != "") {
                    _eSMSTelDtlLst.Add(new eSMSTelDtl() { wTelNo = _item.wSMSTel, wAgentCodeIn = _item.wSMSTel, wLang = _langStr });
                }

                _eSMSLst.Add(new eSMSExten() {
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wLineGrp = LoginInfo.wLineGrp,
                    wDate = _item.wDate.AddHours(8),
                    wCurDateTime = System.DateTime.UtcNow.AddHours(8),
                    wMessage = _item.wMessage,
                    wSendGrp = (_item.wSMSTel != "" || _item.wSMSTel == null) ? _item.wSMSTel + ";" : "",
                    wRelatedAgentCodeIn = "",
                    wSendDateTime = _item.wDate,
                    wShift = LoginInfo.wInputShift,
                    wType = SMSTemplateType.SMS_CRM_PROMOTIONSMSAGENTPREVIEW.ToString(),
                    wStatus = _smsStatus,
                    wRoomId = null,
                    wIsSentUpLvl = 'N',
                    wBatchNo = _item.wDate.AddHours(8).ToString(ConstantString.STR_DATETIME_TRAN_BATCHNO),
                    wReferRid = 0,
                    wActionDt = _item.wDate,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wUpdDt = System.DateTime.UtcNow.AddHours(8),
                    wSendType = "AGENT"
                });

                _smsMsgLst.Add(new eSMSMessage {
                    wLang = _langStr,
                    wRefRowID = _eSMSLst.Count(),
                    wMessage = _item.wMessage
                });
            }

            SetProcessSMSModel _rt = new SetProcessSMSModel() {
                pDataSMS = _eSMSLst,
                pDataSMSMsg = _smsMsgLst,
                pMainCompNo = LoginInfo.wCompNo,
                pDataSMSTelDtl = _eSMSTelDtlLst
            };

            SMSProcess _sms = new SMSProcess();
            string _u = string.Empty;
            _u = await _sms.SendSMS(_rt);

            if (_u == "OK") {
                ShowMessage(DialogType.Information, Lang.txtSendSMSSuccess);
            } else {
                ShowMessage(DialogType.Error, Lang.txtSendSMSFail + "\n" + _sms.SendSMS(_rt));
            }
        }
        #endregion SMS
    }
}