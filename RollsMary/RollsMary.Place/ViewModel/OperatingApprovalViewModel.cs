using GalaSoft.MvvmLight.Command;
using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Place.ViewModel {
    public class OperatingApprovalViewModel : Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OperatingApprovalViewModel>(TypeKey);
        }

        #region private properties

        private IPlaceRepository __repository;
        #endregion private properties
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.OPERATINGAPPROVAL;
            ModuleTitle = Lang.typeOPERATINGAPPROVAL_Core;
            TitleName = Lang.typeOPERATINGAPPROVAL_Core;
            base.Set_ViewModel();
        }

        #region Constructor
        public OperatingApprovalViewModel(IPlaceRepository repository) {
            __repository = repository;
        }
        #endregion
        #region properties
        private ObservableCollection<GetOperateTranDtl_PLACEResult> _OperateTranDtl_PLACEResult;
        public ObservableCollection<GetOperateTranDtl_PLACEResult> OperateTranDtl_PLACEResult {
            get { return _OperateTranDtl_PLACEResult; }
            set { Set(() => OperateTranDtl_PLACEResult, ref _OperateTranDtl_PLACEResult, value); }
        }

        public int CompNo { get; set; }
        public string StatusPlace { get; set; }

        #endregion

        #region Command
        //Grid Command
        private ICommand _ApproveGrid;
        public ICommand ApproveGrid {
            get {
                if (_ApproveGrid == null) {
                    _ApproveGrid = new RelayCommand<object>((param) => ApproveData(param));
                }
                return _ApproveGrid;
            }
        }

        private ICommand _RejectGrid;
        public ICommand RejectGrid {
            get {
                if (_RejectGrid == null) {
                    _RejectGrid = new RelayCommand<object>((param) => RejectData(param));
                }
                return _RejectGrid;
            }
        }
        #endregion

        #region public functions
        public override void Preload() {
            if (ParamIn != null && ParamIn.bData is int) {
                CompNo = (int)ParamIn.bData;
            }
            LoadData();

            base.Preload();
        }
        #endregion

        #region private functions
        private async void LoadData() {
            try {
                IsBusy = true;
                GetOperateTranDtl_PLACERt _rt = new GetOperateTranDtl_PLACERt();
                _rt.pCompNo = CompNo;
                GetOperateTranDtl_PLACERp _a = await __repository.GetOperateTranDtl_PLACE(_rt);
                if (_a.msg == "OK") {
                    if (_a.wRecordCount > 0) {
                        OperateTranDtl_PLACEResult = new ObservableCollection<GetOperateTranDtl_PLACEResult>(_a.wLst);
                    } else {
                        if (OperateTranDtl_PLACEResult != null) {
                            OperateTranDtl_PLACEResult.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _a.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void ApproveData(object pRecord) {
            var obj = (GetOperateTranDtl_PLACEResult)pRecord;
            StatusPlace = "2";
            //  obj.wStatusPlace = "2";
            Check_ActionCodeProcess("APPROVEDATA", new ModelBase() {//APPROVE衝突了，換一個wActionType
                bData = obj,
                bActionType = ActionType.EDIT
            });
        }

        private void RejectData(object pRecord) {
            var obj = (GetOperateTranDtl_PLACEResult)pRecord;
            StatusPlace = "3";
            //obj.wStatusPlace = "3";
            Check_ActionCodeProcess("REJECT", new ModelBase() {
                bData = obj,
                bActionType = ActionType.EDIT
            });
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Save
            //CreatePageAgentRoveDtl(pParam);
            if (pParam != null && pParam.bData is GetOperateTranDtl_PLACEResult) {
                SetData(pParam.bData as GetOperateTranDtl_PLACEResult);
            }
        }

        private async void SetData(GetOperateTranDtl_PLACEResult pData) {
            if (pData != null) {
                SetProcessOperatingApprovalRt _rt = new SetProcessOperatingApprovalRt();
                _rt.pOperateTranDtlRID = pData.RowID;
                _rt.pStatusOperate = pData.wStatusOperate;
                _rt.pSetStatusPlace = StatusPlace;// pData.wStatusPlace;
                _rt.pRolling = pData.wRolling;
                _rt.pWinLoss = pData.wWinLoss;
                _rt.pUpdBy = base.UpdateUserRid ?? 0;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                SetProcessOperatingApprovalRp _rtn = await __repository.SetProcessOperatingApproval(_rt);
                if (_rtn.msg == "OK" && _rtn.wLst != null && _rtn.wLst.Length > 0 && _rtn.wLst.FirstOrDefault().RowID != 0) {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    ProcessSMS(pData, _rtn.wLst.FirstOrDefault());
                    base.Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                }
            }
        }

        private void ProcessSMS(GetOperateTranDtl_PLACEResult pWorkingData, SetProcessOperatingApprovalResult pData) {
            if (pData != null) {
                List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                string _reqSendSMS = SysInfo.GetLoginInfoCtrlParam("IS_OPERATESMS_SEND_BY_PLACE", LoginInfo.wLineGrp);//
                                                                                                                      // Utils.GetLoginInfoCtrlParam("IS_OPERATESMS_SEND_BY_PLACE", LoginInfo.wLineGrp);
                                                                                                                      // Send SMS for 確認開場, 確認加彩, 確認離場
                string[] _statusOperateSendSMS = { "2", "5", "6" };

                if (_reqSendSMS == "Y" && pWorkingData.wStatusPlace == "2" && _statusOperateSendSMS.Contains(pWorkingData.wStatusOperate)) {
                    //if (Utils.GetLoginInfoCtrlParam("IS_ENABLE_SMS_MULTLANG") == "Y") {
                    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                    if (pWorkingData.wStatusOperate == "2") {
                        if (pData.wSeqNo == 1)
                            _smsModel.SMSType = SMSTemplateType.SMS_OPERATE_OPEN;
                        else if (pData.wSeqNo > 1)
                            _smsModel.SMSType = SMSTemplateType.SMS_OPERATE_OPENCONT;
                    } else if (pWorkingData.wStatusOperate == "5") {
                        _smsModel.SMSType = SMSTemplateType.SMS_OPERATE_ADDCAPITAL;
                    } else if (pWorkingData.wStatusOperate == "6") {
                        if (pData.wSeqNo == 1)
                            _smsModel.SMSType = SMSTemplateType.SMS_OPERATE_CLOSE;
                        else if (pData.wSeqNo > 1)
                            _smsModel.SMSType = SMSTemplateType.SMS_OPERATE_CLOSECONT;
                    }
                    _smsModel.wAgentCodeIn = pData.wAgentCodeIn;
                    _smsModel.RowID = pData.RowID;
                    //wSeqNo還沒設置    pData.wSeqNo
                    _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                    _smsModel.pTelNo = pData.wIntroducer;
                    //_smsModel.pData = pData;
                    _smsModel.ActionType = 'I';
                    _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                    smsModelList.Add(_smsModel);
                    BaseSetSMS(smsModelList);

                    /* } else {
                         SMSTemplateType pSMSType = SMSTemplateType.NULL;
                         if (pWorkingData.wStatusOperate == "2") {
                             if (pData.wSeqNo == 1)
                                 pSMSType = SMSTemplateType.SMS_OPERATE_OPEN;
                             else if (pData.wSeqNo > 1)
                                 pSMSType = SMSTemplateType.SMS_OPERATE_OPENCONT;
                         } else if (pWorkingData.wStatusOperate == "5") {
                             pSMSType = SMSTemplateType.SMS_OPERATE_ADDCAPITAL;
                         } else if (pWorkingData.wStatusOperate == "6") {
                             if (pData.wSeqNo == 1)
                                 pSMSType = SMSTemplateType.SMS_OPERATE_CLOSE;
                             else if (pData.wSeqNo > 1)
                                 pSMSType = SMSTemplateType.SMS_OPERATE_CLOSECONT;
                         }
                         CreatePopup(typeof(PopupSMSPreviewView), pSMSType.ToString(), new ModelBase() { bData = pWorkingData });
                     }
                     */
                }
            }
        }
        #endregion
    }
}
