using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Resources;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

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
        }

        private async void LoadData() {
            IsBusy = true;
            try {
                if (ParamIn.bData != null && !(ParamIn.bData is GetIOURejectLogResult)) {
                    ShowMessage(DialogType.Error, Lang.global_msgInfoInputMissing);
                    return;
                }

                GetIOURejectLogData = (GetIOURejectLogResult)ParamIn.bData;

                await Task.Run(() => {
                    var _smsList = SendSMSPreview();

                    IList _SMSResultList = (IList)(_smsList);
                    if (_SMSResultList.Count > 0 && _SMSResultList[0] is Share.Models.SMS.SMSResultModel) {
                        Share.Models.SMS.SMSResultModel _sms = (Share.Models.SMS.SMSResultModel)_SMSResultList[0];
                        GetIOURejectLogData.wOriginalMsg = wMessage = _sms.wMessage;
                    }
                });
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgErrSMS + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void SetIOURejectLog() {
            IsBusy = true;
            try {
                GetIOURejectLogData.wModifiedMsg = wMessage;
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
                    SendSMS(_u.wResult.Select(q => q.RowID).FirstOrDefault() ?? 0);
                    Run_CloseCommand(true);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _u.msg);
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private object SendSMSPreview() {
            List<Share.Models.SMS.SetSMSModel> _smsModelList = new List<Share.Models.SMS.SetSMSModel>();
            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();

            string _wRole = string.Empty;
            string _departName = string.Empty;
            string _userCName = string.Empty;


            GetUsr_ByRowId(GetIOURejectLogData.wUpdBy, ref _userCName, ref _departName);

            _smsModel.SMSType = SMSTemplateType.SMS_IOU_REJECT;
            _smsModel.MainCompNo = LoginInfo.wCompMainNo;

            _smsModel.pSMSIOURejectModel = new Share.Models.SMS.SMSIOURejectModel() {
                wReason = string.Concat(IOURejectReasonOptLst.Options.Where(q => q.Key == GetIOURejectLogData.wType).Select(q => q.Title).FirstOrDefault() ?? "", ((GetIOURejectLogData.wType == "OTHER" && !string.IsNullOrEmpty(GetIOURejectLogData.wReason)) ? "-" + GetIOURejectLogData.wReason : "")),
                wApprovedBy = GetIOURejectLogData.wAppByType == "OTHER" ? GetIOURejectLogData.wApprovedBy : string.Concat(IOURejectApprovedByOptLst.Options.Where(q => q.Key == GetIOURejectLogData.wAppByType).Select(q => q.Title).FirstOrDefault() ?? "", (GetIOURejectLogData.wAppByType == "DEVELOP" ? "-" + GetIOURejectLogData.wApprovedBy : "")),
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
                wShiftDate = GetIOURejectLogData.wDate,
                wUpdBy = _departName + " " + _userCName,
                wIsPreview = "Y",
                wContent = string.Empty
            };

            _smsModel.wAgentCodeIn = GetIOURejectLogData.wAgentCodeIn;
            _smsModel.pUpdBy = LoginInfo.wUserRid ?? 0;
            _smsModel.ActionType = 'I';

            _smsModelList.Add(_smsModel);
            _smsModel.pPreviewMode = true;
            _smsModel.pNotSendSMS = true;
            return BasePreviewSMS(_smsModelList);
        }

        private void SendSMS(long? pRowID) {
            List<Share.Models.SMS.SetSMSModel> _smsModelList = new List<Share.Models.SMS.SetSMSModel>();
            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();

            _smsModel.pSMSIOURejectModel = new Share.Models.SMS.SMSIOURejectModel() {
                wAgentCodeIn = GetIOURejectLogData.wAgentCodeIn,
                wIsPreview = "N",
                wContent = GetIOURejectLogData.wModifiedMsg
            };

            _smsModel.RowID = pRowID ?? 0;
            _smsModel.SMSType = SMSTemplateType.SMS_IOU_REJECT;
            _smsModel.MainCompNo = LoginInfo.wCompMainNo;
            _smsModel.wAgentCodeIn = GetIOURejectLogData.wAgentCodeIn;
            _smsModel.pUpdBy = LoginInfo.wUserRid ?? 0;
            _smsModel.ActionType = 'I';

            _smsModelList.Add(_smsModel);
            BaseSetSMS(_smsModelList);
        }

        private void GetUsr_ByRowId(long pRowID, ref string pCName, ref string pDeptName) {
            try {
                GetUsr_ByRowIDForAgentRp _u = __repository.GetUsr_ByRowId(pRowID);
                if (_u.msg == "OK" && _u.wLst != null) {
                    pCName = _u.wLst.wCName;
                    pDeptName = _u.wLst.wDeptDesc;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgErrSMS + _ex.Message);
            }
        }
    }
}
