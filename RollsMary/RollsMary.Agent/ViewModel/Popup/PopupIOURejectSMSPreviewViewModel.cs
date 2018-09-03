using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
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
        private string __agentCodeIn;
        private string __extraNumber;
        private string __extraTelNo;
        private string __agentCName;
        private string __agentCode;
        private string __agentEName;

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

                        __agentCodeIn = _sms.wAgentCodeIn;
                        __agentCName = _sms.wAgentCName;
                        __agentEName = _sms.wAgentEName;
                        __agentCode = _sms.wAgentCode;
                        __extraNumber = _sms.wTelNo;
                        __extraTelNo = _sms.wExtraTelNo;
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
                    await SendSMS(_u.wResult.Select(q => q.RowID).FirstOrDefault() ?? 0);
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
                wUpdBy = _departName + " " + _userCName
            };

            _smsModel.wAgentCodeIn = GetIOURejectLogData.wAgentCodeIn;
            _smsModel.pUpdBy = LoginInfo.wUserRid ?? 0;
            _smsModel.ActionType = 'I';

            _smsModelList.Add(_smsModel);
            _smsModel.pPreviewMode = true;
            _smsModel.pNotSendSMS = true;
            return BasePreviewSMS(_smsModelList);
        }

        private async Task SendSMS(long? pRowID) {
            string _sendNumber = string.Empty;
            string _taskKey = Variable.Get_IncrementTaskKey("SMS");
            List<Share.Models.SMS.eSMSExten> _eSMSLst = new List<Share.Models.SMS.eSMSExten>();
            //List<Share.Models.SMS.eSMSTelDtl> _agentTelList = new List<Share.Models.SMS.eSMSTelDtl>();
            List<Share.Models.SMS.eSMSMessage> _smsMsgLst = new List<Share.Models.SMS.eSMSMessage>();
            List<Share.Models.SMS.eSMSTelDtl> _eSMSTelDtlLst = new List<Share.Models.SMS.eSMSTelDtl>();


            //管理層電話, 如果有2個管理層, 會所有管理層及電話以一個header 生成
            List<GetUsrSMSTel_ForManageResult> _ManageSMSTelList = new List<GetUsrSMSTel_ForManageResult>();
            GetUsrSMSTel_ForManageRt _rtSMSTel = new GetUsrSMSTel_ForManageRt() {
                pLineGrp = LoginInfo.wLineGrp,
                pSMSType = SMSTemplateType.SMS_IOU_REJECT,
                pLvlAgentCodeIn = GetIOURejectLogData.wAgentCodeIn,
                pCompNo = LoginInfo.wCompMainNo
            };
            GetUsrSMSTel_ForManageRp _rpSMSTel = __repository.GetUsrSMSTel_ForManage(_rtSMSTel);
            if (_rpSMSTel != null && _rpSMSTel.wLst.Count() > 0) {
                _ManageSMSTelList = _rpSMSTel.wLst.ToList();

                foreach (var _telRecord in _ManageSMSTelList) {
                    _eSMSTelDtlLst.Add(new RollsMary.Share.Models.SMS.eSMSTelDtl {
                        wTelNo = _telRecord.wTel,
                        wSMSGrp = _telRecord.wSMSGrp,
                        wIsIntApp = _telRecord.wIsIntApp,
                        wIsSunPeople = _telRecord.wIsSunPeople,
                        wIsUOApp = _telRecord.wIsUOApp,
                        wIsUOSMS = _telRecord.wIsUOSMS
                    });
                }
            }


            _sendNumber = __extraNumber;
            _sendNumber += (!string.IsNullOrEmpty(__extraNumber) && !string.IsNullOrEmpty(__extraTelNo)) ? "," + __extraTelNo : __extraTelNo;
            /*
            if (!string.IsNullOrEmpty(_sendNumber)) {
                string[] extraNumberLst = _sendNumber.Split(',');
                foreach (string number in extraNumberLst) {
                    if (_agentTelList != null && _agentTelList.Where(p => p.wTelNo == number).Count() == 0)
                        _agentTelList.Add(new RollsMary.Share.Models.SMS.eSMSTelDtl() { wTelNo = number, wAgentCodeIn = _sendNumber });
                }
            }
            */

            _sendNumber += ";";
            Share.Models.SMS.eSMSExten _data = new Share.Models.SMS.eSMSExten() {
                wCompNo = LoginInfo.wCompNo,
                wCageCodeIn = LoginInfo.wCageCodeIn,
                wLineGrp = LoginInfo.wLineGrp,
                wDate = DateTime.UtcNow.AddHours(8),
                wCurDateTime = DateTime.UtcNow.AddHours(8),
                wMessage = GetIOURejectLogData.wModifiedMsg,
                wAgentLevel = 99,
                wSendGrp = _sendNumber ?? "",
                wRelatedAgentCodeIn = "",
                wSendDateTime = DateTime.UtcNow.AddHours(8),
                wShift = LoginInfo.wInputShift,
                wType = SMSTemplateType.SMS_IOU_REJECT,
                wStatus = "Q",
                wRoomId = null,
                wIsSentUpLvl = 'N',
                wBatchNo = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_TRAN_BATCHNO),
                wReferRid = pRowID,
                wActionDt = null,  //__SMSActionDt,
                wUpdBy = GetIOURejectLogData.wUpdBy,
                wUpdDt = DateTime.UtcNow.AddHours(8),
                wSendType = "MANAGE"
            };
            _eSMSLst.Add(_data);

            _smsMsgLst.Add(new RollsMary.Share.Models.SMS.eSMSMessage {
                wMessage = GetIOURejectLogData.wModifiedMsg,
                wRefRowID = 0
            });

            /*
            foreach (Share.Models.SMS.eSMSTelDtl _agentTel in _agentTelList) {
                _agentTel.wLang = "HKG";
                _eSMSTelDtlLst.Add(_agentTel);
            }
             */

            Share.Models.SMS.SetProcessSMSModel _rt = new Share.Models.SMS.SetProcessSMSModel() {
                pDataSMS = _eSMSLst,
                pDataSMSMsg = _smsMsgLst,
                pMainCompNo = LoginInfo.wCompNo,
                pDataSMSTelDtl = _eSMSTelDtlLst
            };

            RollsMary.SMS.ViewModel.SMSProcess sms = new RollsMary.SMS.ViewModel.SMSProcess();
            string _u = string.Empty;
            _u = await sms.SendSMS(_rt);

            if (_u == "OK") {
                List<FieldModel> _fieldModelList = new List<FieldModel>() {
                new FieldModel() { ID = "wAgentCode", Name = Lang.global_txtAgent },
                new FieldModel() { ID = "wTelNo", Name = Lang.global_txtTelNo },
                new FieldModel() { ID = "wMessage", Name = Lang.global_txtSMS, DataTemplate_Name = "Template_wMessage" }
                };

                List<object> _smsResultList = new List<object>();
                Share.Models.SMS.SMSResultModel _SMSResultModel = new Share.Models.SMS.SMSResultModel();
                _SMSResultModel.wAgentCName = __agentCName;
                _SMSResultModel.wAgentCodeIn = __agentCodeIn;
                _SMSResultModel.wAgentCode = __agentCode;
                _SMSResultModel.wAgentEName = __agentEName;
                _SMSResultModel.wTelNo = _sendNumber;
                _SMSResultModel.wMessage = GetIOURejectLogData.wModifiedMsg;
                _smsResultList.Add(_SMSResultModel);

                SetTaskInProgress(false, "SMS", _taskKey, Lang.global_txtAlreadySent + "SMS" + Lang.SMS_IOU_REJECT, true,
                  new ModelBase() {
                      bData = new SMSResultModel() {
                          FieldModelList = _fieldModelList,
                          SMSDataList = _smsResultList
                      }
                  }, "RollsMary.Base.dll", "RollsMary.Base.View.Popup.PopupSMSOperationView", null, false, false);

                ShowMessage(DialogType.Information, Lang.txtSendSMSSuccess);
            } else {
                ShowMessage(DialogType.Error, Lang.txtSendSMSFail + "\n" + _u);
            }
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
