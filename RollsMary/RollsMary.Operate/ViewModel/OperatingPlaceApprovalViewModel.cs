using GalaSoft.MvvmLight.Command;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;


namespace RollsMary.Operate.ViewModel {
    /// <summary>
    /// 營運確認
    /// </summary>
    public class OperatingPlaceApprovalViewModel : Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OperatingPlaceApprovalViewModel>(TypeKey);
        }

        #region private properties

        private IOperateDbRepository __repository;
        #endregion private properties
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.OPERATINGPLACEAPPROVAL;
            ModuleTitle = Lang.typeOPERATINGPLACEAPPROVAL_Core;
            TitleName = Lang.typeOPERATINGPLACEAPPROVAL_Core;
            base.Set_ViewModel();
        }

        #region Constructor
        public OperatingPlaceApprovalViewModel() {
            __repository = new OperateDbRepository();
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
            } else {
                CompNo = LoginInfo.wCompNo;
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
            //obj.wStatusPlace = "2";
            StatusPlace = "2";
            Check_ActionCodeProcess("APPROVEDATA", new ModelBase() {//APPROVE衝突了，換一個wActionType
                bData = obj,
                bActionType = ActionType.EDIT
            });
        }

        private void RejectData(object pRecord) {
            var obj = (GetOperateTranDtl_PLACEResult)pRecord;
            // obj.wStatusPlace = "3";
            StatusPlace = "3";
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
                try {
                    IsBusy = true;
                    SetProcessOperatingApprovalRt _rt = new SetProcessOperatingApprovalRt();
                    _rt.pOperateTranDtlRID = pData.RowID;
                    _rt.pStatusOperate = pData.wStatusOperate;
                    _rt.pSetStatusPlace = StatusPlace;// pData.wStatusPlace;
                    _rt.pRolling = pData.wLastSectionRolling ?? 0;
                    _rt.pWinLoss = pData.wLastSectionWinLoss ?? 0;
                    _rt.pUpdBy = base.UpdateUserRid ?? 0;
                    _rt.bMainCompNo = LoginInfo.wCompMainNo;

                    SetProcessOperatingApprovalRp _rtn = await __repository.SetProcessOperatingApproval(_rt);
                    if (_rtn.msg == "OK" && _rtn.wLst != null && _rtn.wLst.Length > 0 && _rtn.wLst.FirstOrDefault().RowID != 0) {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        ProcessSMS(pData, _rtn.wLst.FirstOrDefault());
                        // base.Run_CloseCommand();
                        LoadData();
                    } else {
                        
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                    }
                } finally {
                    IsBusy = false;
                }
                
            }
        }

        private void ProcessSMS(GetOperateTranDtl_PLACEResult pWorkingData, SetProcessOperatingApprovalResult pData) {
            if (pData != null) {
                List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                string _reqSendSMS = "Y";// RollsMary直接用"Y",不用看那一支FLAG 了...可能ROLLEX 還有用...改了有錯 // SysInfo.GetLoginInfoCtrlParam("IS_OPERATESMS_SEND_BY_PLACE", LoginInfo.wLineGrp);//
                                         // Utils.GetLoginInfoCtrlParam("IS_OPERATESMS_SEND_BY_PLACE", LoginInfo.wLineGrp);
                                         // Send SMS for 確認開場, 確認加彩, 確認離場
                string[] _statusOperateSendSMS = { "2", "5", "6", "7" };
                string _setStatusPlace = StatusPlace;
                if (_reqSendSMS == "Y" && _setStatusPlace == "2" && _statusOperateSendSMS.Contains(pWorkingData.wStatusOperate)) {
                    //if (Utils.GetLoginInfoCtrlParam("IS_ENABLE_SMS_MULTLANG") == "Y") {
                    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                    if (pWorkingData.wStatusOperate == "2") {
                        if (pData.wSeqNo == 1) //第一場用SMS_OPERATE_RM_OPEN，因為場內開局是不會在這裡確認的
                            _smsModel.SMSType = SMSTemplateType.SMS_OPERATE_RM_OPEN;
                        else if (pData.wSeqNo > 1) //第二場開始的開場用SMS_OPERATE_RM_OPENCONT，因為場內開局是不會在這裡確認的
                            _smsModel.SMSType = SMSTemplateType.SMS_OPERATE_RM_OPENCONT;
                    } else if (pWorkingData.wStatusOperate == "5") {
                        _smsModel.SMSType = SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL;
                    } else if (pWorkingData.wStatusOperate == "6") {
                        if (pData.wSeqNo == 1) //第一場用SMS_OPERATE_RM_CLOSE，因為場內離場是不會在這裡確認的
                            _smsModel.SMSType = SMSTemplateType.SMS_OPERATE_RM_CLOSE;
                        else if (pData.wSeqNo > 1) //第二場開始的離場用SMS_OPERATE_RM_OPENCONT，因為場內離場是不會在這裡確認的
                            _smsModel.SMSType = SMSTemplateType.SMS_OPERATE_RM_CLOSECONT;
                    }
                    if (pWorkingData.wStatusOperate != "7") {
                        _smsModel.wAgentCodeIn = pData.wAgentCodeIn;
                        _smsModel.RowID = pData.RowID;
                        //wSeqNo還沒設置    pData.wSeqNo
                        _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                        _smsModel.pTelNo = pData.wIntroducer;
                        //_smsModel.pData = pData;
                        _smsModel.ActionType = 'I';
                        _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                        _smsModel.pSectionNo = pWorkingData.wLastSectionNo;
                        smsModelList.Add(_smsModel);
                        // BaseSetSMS(smsModelList);
                        SendSMSOperateDb(smsModelList, false, null, null);
                    } else {
                        ProcessUpdateRatioSMS(pWorkingData, pData);

                    }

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

        private async void ProcessUpdateRatioSMS(GetOperateTranDtl_PLACEResult pWorkingData, SetProcessOperatingApprovalResult pData) {
            GetOperateTranSectionTempRp _a = await __repository.GetOperateTranSectionTemp(new GetOperateTranSectionTempRt() { pOperateTranDtlRID = pWorkingData.RowID });
            GetOperateTranSectionTempResult _tempLst = new GetOperateTranSectionTempResult();

            if (_a.msg == "OK") {
                if (_a.wRecordCount > 0) {
                    _tempLst = _a.wLst.FirstOrDefault();
                    // 1 設定中, 2 要求開場, 
                    // 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場
                    // 9 已取消, 10 已離場, 11 己結算
                    string _smsType = "";
                    List<Share.Models.SMS.SetSMSModel> _smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                    ////修改佔成局數會有變化, 所以需要發離場SMS.
                    ////注意：從第一場的第二局開始離場SMS的template是SMS_OPERATE_CLOSECONT
                    //if (wSeqNo > 1 || (wSeqNo == 1 && wLastSectionNo > 1)) {
                    //    _smsType = SMSTemplateType.SMS_OPERATE_RM_CLOSECONT;
                    //} else {
                    //    _smsType = SMSTemplateType.SMS_OPERATE_RM_CLOSE;
                    //}

                    //如果是修改佔成的l離場，直接用開場的template
                    _smsType = SMSTemplateType.SMS_OPERATE_RM_CLOSE;

                    if (!string.IsNullOrEmpty(_smsType)) {
                        Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                        _smsModel.wAgentCodeIn = pData.wAgentCodeIn;
                        _smsModel.SMSType = _smsType;
                        _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                        _smsModel.ActionType = 'I';
                        _smsModel.RowID = pData.RowID;
                        _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                        _smsModel.pSectionNo = pWorkingData.wLastSectionNo;
                        _smsModel.pIsUpdateRatio = true;
                        _smsModelList.Add(_smsModel);
                    }

                    //加彩SMS
                    if (_tempLst.wNextCapitalTemp > 0) {
                        _smsType = SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL;
                        Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                        _smsModel.wAgentCodeIn = pData.wAgentCodeIn;
                        _smsModel.SMSType = _smsType;
                        _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                        _smsModel.ActionType = 'I';
                        _smsModel.RowID = pData.RowID;
                        _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                        _smsModel.pSectionNo = _tempLst.wLastSectionNo;
                        _smsModel.pIsUpdateRatio = true;
                        _smsModelList.Add(_smsModel);
                    }

                    //2017.6.26 修成的sms暫時不發送
                    //if (_tempLst.wCompChgLst != null && _tempLst.wCompChgLst.Count() > 0) {
                    //    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                    //    _smsModel.wAgentCodeIn = pData.wAgentCodeIn;
                    //    _smsModel.SMSType = SMSTemplateType.SMS_OPERATE_RM_UPRATIO;
                    //    _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                    //    _smsModel.ActionType = 'I';
                    //    _smsModel.RowID = pData.RowID;
                    //    _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                    //    _smsModel.pIsUpdateRatio = true;
                    //    _smsModel.pSectionNo = _tempLst.wLastSectionNo;
                    //    _smsModelList.Add(_smsModel);
                    //}


                    //如果是修改佔成的開場，直接用開場的template
                    _smsType = SMSTemplateType.SMS_OPERATE_RM_OPEN;

                    if (!string.IsNullOrEmpty(_smsType)) {
                        Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                        _smsModel.wAgentCodeIn = pData.wAgentCodeIn;
                        _smsModel.SMSType = _smsType;
                        _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                        _smsModel.ActionType = 'I';
                        _smsModel.RowID = pData.RowID;
                        _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                        _smsModel.pSectionNo = _tempLst.wLastSectionNo;
                        _smsModel.pIsUpdateRatio = true;
                        _smsModelList.Add(_smsModel);
                    }

                    if (_smsModelList != null && _smsModelList.Count > 0) {
                        List<long> _compChgLst = _tempLst.wCompChgLst.ToList();
                        SendSMSOperateDb(_smsModelList, false, _compChgLst, null);
                    }
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _a.msg);
            }

        }

        #endregion
    }
}
