using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Resources;
using System.Collections;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Agent.ViewModel.Popup {
    public class PopupIOURejectSMSPreviewViewModel : ViewModelBase {

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupIOURejectSMSPreviewViewModel>(TypeKey);
            /**************************************************************/
        }

        private IAgentRepository __repository;

        public PopupIOURejectSMSPreviewViewModel(IAgentRepository pRepository) {
            __repository = pRepository;
        }

        private string __wMessage;
        public string wMessage {
            get { return __wMessage; }
            set { Set(() => wMessage, ref __wMessage, value); }
        }

        private GetIOURejectLogResult __GetIOURejectLogData;
        public GetIOURejectLogResult GetIOURejectLogData {
            get {
                return __GetIOURejectLogData;
            }
            set {
                Set(() => GetIOURejectLogData, ref __GetIOURejectLogData, value);
            }
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPIOUREJECTSMSPREVIEW;
            ModuleTitle = "POPUPIOUREJECTSMSPREVIEW";
            this.TitleName = Lang.txtPopupIOURejectSMSPreview;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override void Run_SaveCommand() {
            SetIOURejectLog();
            base.Run_SaveCommand();
            Run_CloseCommand(true);
        }

        private void LoadData() {
            IsBusy = true;
            try {
                if (ParamIn.bData != null && !(ParamIn.bData is GetIOURejectLogResult)) {
                    ShowMessage(DialogType.Error, Lang.global_msgInfoInputMissing);
                    return;
                }

                GetIOURejectLogData = (GetIOURejectLogResult)ParamIn.bData;

                var _smsList = SendSMS(true);

                IList _SMSResultList = (IList)(_smsList);
                if (_SMSResultList.Count > 0 && _SMSResultList[0] is Share.Models.SMS.SMSResultModel) {
                    Share.Models.SMS.SMSResultModel _sms = (Share.Models.SMS.SMSResultModel)_SMSResultList[0];

                    wMessage = _sms.wMessage;
                }

            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgErrSMS + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void SetIOURejectLog() {
            IsBusy = true;
            try {
                List<GetIOURejectLogResult> _pIOURejectLogData = new List<GetIOURejectLogResult>();
                _pIOURejectLogData.Add(GetIOURejectLogData);

                SetIOURejectLogRt _pSetRt = new SetIOURejectLogRt {
                    pIOURejectLogListData = _pIOURejectLogData.ToArray(),
                    bActionType = 'I',
                    bMainCompNo = LoginInfo.wCompNo
                };
                SetIOURejectLogRp _u = await __repository.SetIOURejectLog(_pSetRt);
                //for testing sp return msg
                if (_u.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    SendSMS(false, _u.wResult.Select(q => q.RowID).FirstOrDefault() ?? 0);
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private object SendSMS(bool pIsPreivew, long pRowID = 0) {
            List<Share.Models.SMS.SetSMSModel> _smsModelList = new List<Share.Models.SMS.SetSMSModel>();
            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();

            string _wRole = string.Empty;

            _smsModel.SMSType = SMSTemplateType.SMS_IOU_REJECT;
            _smsModel.MainCompNo = LoginInfo.wCompMainNo;
            _smsModel.RowID = pRowID;

            _smsModel.pSMSIOURejectModel = new Share.Models.SMS.SMSIOURejectModel() {
                wReason = string.Concat(IOURejectReasonOptLst.Options.Where(q => q.Key == GetIOURejectLogData.wType).Select(q => q.Title).FirstOrDefault() ?? "", ((GetIOURejectLogData.wType == "OTHER" && !string.IsNullOrEmpty(GetIOURejectLogData.wReason)) ? "-" + GetIOURejectLogData.wReason : "")),
                wApprovedBy = string.Concat(IOURejectApprovedByOptLst.Options.Where(q => q.Key == GetIOURejectLogData.wAppByType).Select(q => q.Title).FirstOrDefault() ?? "", (GetIOURejectLogData.wAppByType == "DEVELOP" ? "-" + GetIOURejectLogData.wApprovedBy : (GetIOURejectLogData.wAppByType == "OTHER") ? GetIOURejectLogData.wApprovedBy : "")),
                wShift = ShiftLst.Options.Where(q => q.Key == GetIOURejectLogData.wShift.ToString()).Select(q => q.Title).FirstOrDefault() ?? "",
                wAgentCodeIn = GetIOURejectLogData.wAgentCodeIn,
                wUpdDt = GetIOURejectLogData.wUpdDt,
                wAgentCodeIn_Auth = GetIOURejectLogData.wAgentCodeIn_Auth,
                wTelbCustomerID = GetIOURejectLogData.wTelbCustomerID,
                wCustCName = GetIOURejectLogData.wCustCName,
                wCustomer = GetIOURejectLogData.wCustomer,
                wRole = GetIOURejectLogData.wRole,
                wCurrCode = GetIOURejectLogData.wCurrCode,
                wAmount = GetIOURejectLogData.wAmount,
                wShowCreditInfo = GetIOURejectLogData.wShowCreditInfo.ToString(),
                wShowUpLvlCreditInfo = GetIOURejectLogData.wShowUpLvlCreditInfo.ToString(),
                wRemark = GetIOURejectLogData.wRemark,
                wShiftDate = GetIOURejectLogData.wDate
            };

            _smsModel.wAgentCodeIn = GetIOURejectLogData.wAgentCodeIn;
            _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
            _smsModel.ActionType = 'I';

            _smsModelList.Add(_smsModel);
            if (pIsPreivew) {
                _smsModel.pPreviewMode = pIsPreivew;
                _smsModel.pNotSendSMS = pIsPreivew;
                return BasePreviewSMS(_smsModelList);
            } else {
                BaseSetSMS(_smsModelList);
            }
            return null;
        }
    }
}
