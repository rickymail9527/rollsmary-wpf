using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace RollsMary.Base.ViewModel {

    public partial class ViewModelBase : GalaSoft.MvvmLight.ViewModelBase, IDisposable {

        public void SendSMSCentre(string pGuid, List<SetTransferCentreSMSModel> pTransferCentreLst) {
            BaseRepository __repository = new BaseRepository();
            string _SMSType = "";
            List<object> _smsResultList = new List<object>();
            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();
            Share.Models.SMS.SetSMSModel _tmpSMSModel = new Share.Models.SMS.SetSMSModel();
            List<Share.Models.SMS.SetSMSCentreModel> smsCentreModelList = new List<Share.Models.SMS.SetSMSCentreModel>();
            List<string> agentList = new List<string>();
            List<AgentListRt> _ChipBCSAgentLst = new List<AgentListRt>() { };
            List<long> _IOURowIDLst = new List<long>();
            List<long> _excludeTranIDLst = new List<long>();
            List<long> _TranRowIDLst = new List<long>();
            //loop TransferCentreResult
            int holdCardCount = 0;
            foreach (SetTransferCentreSMSModel _result in pTransferCentreLst) {
                long _RowIDForSetSMS = (long)_result.RowID;
                Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                Share.Models.SMS.SetSMSCentreModel _smsCentreModel = new Share.Models.SMS.SetSMSCentreModel();
                _IOURowIDLst = new List<long>();
                if (!_excludeTranIDLst.Contains(_RowIDForSetSMS)) {
                    //IOU
                    if (_result.wTransferType == TransferType.IOU.ToString()) {
                        if ((_result.wTranType ?? "VOID").EndsWith("R") || _result.wTransferTranType == TransferTranType.VOID.ToString()) {
                            _SMSType = SMSTemplateType.SMS_IOURTN;
                        } else {
                            _SMSType = SMSTemplateType.SMS_IOU;
                        }
                        foreach (SetTransferCentreSMSModel _tmpResult in pTransferCentreLst) {
                            if (_result.wTranAgentCodeIn == _tmpResult.wTranAgentCodeIn && _tmpResult.wType == "H")
                                holdCardCount++;
                            if (_result.wTranAgentCodeIn == _tmpResult.wTranAgentCodeIn
                                //&& ((_result.wTranType ?? "VOID").EndsWith("R") || _result.wTransferTranType == TransferTranType.VOID.ToString())
                                && (_tmpResult.wTransferType == TransferType.IOU.ToString() || _tmpResult.wTransferType == TransferType.SPIOU.ToString())) {
                                _IOURowIDLst.Add((long)_tmpResult.RowID);
                                _excludeTranIDLst.Add((long)_tmpResult.RowID);
                            }
                        }
                        _smsModel.RowID = _RowIDForSetSMS;
                        _smsModel.SMSType = _SMSType;
                        _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                        _smsModel.ActionType = 'I';
                        _smsModel.pUpdBy = UpdateUserRid;
                        _smsModel.pGuid = pGuid;
                        _smsModel.pIsVoid = _result.wTransferTranType == TransferTranType.VOID.ToString() ? "Y" : "N";
                        _smsModel.pFlowCd = _result.wFlowCd;
                    } else if (_result.wTransferType == TransferType.SPIOU.ToString()) {
                        if (_result.wType == "F")
                            _SMSType = SMSTemplateType.SMS_IOU_FOREIGN;
                        else
                            _SMSType = SMSTemplateType.SMS_IOU_OPERATE;
                        if (_result.wTransferTranType == TransferTranType.VOID.ToString()) {
                            GetSpecialIOUTran_Base_ByRowIDResultRp _SpecialIOUTran_Base_ByRowIDRp = __repository.GetSpecialIOUTran_Base_ByRowID(_result.RowID ?? 0);
                            GetSpecialIOUTran_Base_ByRowIDResult _SpecialIOUResult = _SpecialIOUTran_Base_ByRowIDRp.wResult;
                            _result.wTranType = _SpecialIOUResult.wTranType;
                        }
                        if (_result.wTranType != "TSR" && _result.wTranType != "TSO" && _result.wTranType != "CWR" && _result.wTranType != "CWO" && !_result.wTranType.Contains("O") && SysInfo.GetLoginInfoCtrlParam("IS_ENABLE_SMS_SPECIALIOU") == "Y") {
                            if (_result.wType == "F") {
                                _SMSType = SMSTemplateType.SMS_IOURTN_FOREIGN;
                            } else {
                                _SMSType = SMSTemplateType.SMS_IOURTN_OPERATE;
                            }
                            //foreach (SetTransferCentreSMSModel _tmpResult in pTransferCentreLst) {
                            //    if (_result.wTranAgentCodeIn == _tmpResult.wTranAgentCodeIn
                            //        && _result.wTranType.EndsWith("R")
                            //        && (_tmpResult.wTransferType == TransferType.IOU.ToString() || _tmpResult.wTransferType == TransferType.SPIOU.ToString())) {
                            //        _IOURowIDLst.Add((long)_tmpResult.RowID);
                            //        _excludeTranIDLst.Add((long)_tmpResult.RowID);
                            //    }
                            //}
                        } else if (_result.wTransferTranType == TransferTranType.VOID.ToString()) {
                            //foreach (SetTransferCentreSMSModel _tmpResult in pTransferCentreLst) {
                            //    if (_result.wTranAgentCodeIn == _tmpResult.wTranAgentCodeIn
                            //        && (_tmpResult.wTransferType == TransferType.IOU.ToString() || _tmpResult.wTransferType == TransferType.SPIOU.ToString())) {
                            //        _IOURowIDLst.Add((long)_tmpResult.RowID);
                            //        _excludeTranIDLst.Add((long)_tmpResult.RowID);
                            //    }
                            //}
                        }
                        foreach (SetTransferCentreSMSModel _tmpResult in pTransferCentreLst) {
                            if (_result.wTranAgentCodeIn == _tmpResult.wTranAgentCodeIn && _tmpResult.wType == "H")
                                holdCardCount++;
                            if (_result.wTranAgentCodeIn == _tmpResult.wTranAgentCodeIn
                                && (_tmpResult.wTransferType == TransferType.IOU.ToString() || _tmpResult.wTransferType == TransferType.SPIOU.ToString())) {
                                _IOURowIDLst.Add((long)_tmpResult.RowID);
                                _excludeTranIDLst.Add((long)_tmpResult.RowID);
                            }
                        }
                        _smsModel.RowID = _RowIDForSetSMS;
                        _smsModel.SMSType = _SMSType;
                        _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                        _smsModel.ActionType = 'I';
                        _smsModel.pUpdBy = UpdateUserRid;
                        _smsModel.pGuid = pGuid;
                        _smsModel.pIsVoid = _result.wTransferTranType == TransferTranType.VOID.ToString() ? "Y" : "N";
                    } else if (_result.wTransferType == TransferType.CHIP.ToString() && _result.wType == "I") {
                        if (_result.wIsInternalTran == 'N' && _result.wTranType != "UPDATE") {
                            _SMSType = SMSTemplateType.SMS_CHIPI;
                            _smsModel.RowID = _RowIDForSetSMS;
                            _smsModel.SMSType = _SMSType;
                            _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                            _smsModel.ActionType = 'I';
                            _smsModel.pUpdBy = UpdateUserRid;
                            _smsModel.pGuid = _result.wGUID ?? pGuid;
                            _smsModel.pIsVoid = _result.wTransferTranType == TransferTranType.VOID.ToString() ? "Y" : "N";
                            foreach (SetTransferCentreSMSModel _tmpResult in pTransferCentreLst) {
                                if (_result.wTranAgentCodeIn == _tmpResult.wTranAgentCodeIn
                                    && _result.wCurrCode == _tmpResult.wCurrCode
                                    && _result.wType == _tmpResult.wType
                                    && _result.wTransferType == _tmpResult.wTransferType) {
                                    if (_tmpResult.wIsInternalTran == 'N') {
                                        _TranRowIDLst.Add((long)_tmpResult.RowID);
                                        _excludeTranIDLst.Add((long)_tmpResult.RowID);
                                    }
                                }
                            }
                            _smsModel.pRowIDList = _TranRowIDLst;
                            smsModelList.Add(_smsModel);
                            _TranRowIDLst = new List<long>();
                        }
                    } else if (_result.wTransferType == TransferType.CUSTCHIP.ToString()) {
                        if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SCMV3", "") == "Y") {
                            _SMSType = SMSTemplateType.SMS_SCMV3_CUSTSTORE;
                        } else {
                            _SMSType = SMSTemplateType.SMS_CUSTSTORE;
                        }
                        _smsModel.RowID = _RowIDForSetSMS;
                        _smsModel.SMSType = _SMSType;
                        _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                        _smsModel.ActionType = 'I';
                        _smsModel.pUpdBy = UpdateUserRid;
                        _smsModel.pGuid = pGuid;
                        _smsModel.pIsVoid = _result.wTransferTranType == TransferTranType.VOID.ToString() ? "Y" : "N";
                        smsModelList.Add(_smsModel);
                    } else {
                        if (_result.wTransferType != TransferType.IOUSTORE.ToString() && _result.wTranType != "UPDATE") {
                            if ((!agentList.Contains(_result.wTranAgentCodeIn) && _result.wIsInternalTran != 'Y') || (_result.wType == "H")) {
                                int IOUTranCount = 0;
                                if (_result.wType == "H") {
                                    foreach (SetTransferCentreSMSModel _tmpResult in pTransferCentreLst) {
                                        if ((_tmpResult.wTransferType == TransferType.IOU.ToString() || _tmpResult.wTransferType == TransferType.SPIOU.ToString())
                                            && _result.wTranAgentCodeIn == _tmpResult.wTranAgentCodeIn)
                                            IOUTranCount++;
                                    }
                                } else if (_result.wType != "H") {
                                    agentList.Add(_result.wTranAgentCodeIn);
                                    if (_result.wTranType == "CS") {
                                        _ChipBCSAgentLst.Add(new AgentListRt() { wAgentCodeIn = _result.wTranAgentCodeIn });
                                    }
                                }
                                if (_result.wType != "H" || (_result.wType == "H" && IOUTranCount > 0)) {
                                    _SMSType = SMSTemplateType.SMS_TRANSFER_CENTRE;
                                    if (_result.wType == "H") {
                                        _SMSType = SMSTemplateType.SMS_IOU_HOLDCARD;
                                    }
                                    _smsCentreModel.SMSType = _SMSType;
                                    _smsCentreModel.MainCompNo = LoginInfo.wCompMainNo;
                                    _smsCentreModel.ActionType = 'I';
                                    _smsCentreModel.pUpdBy = UpdateUserRid;
                                    _smsCentreModel.pGuid = _result.wGUID ?? pGuid;
                                    _smsCentreModel.wAgentCodeIn = _result.wTranAgentCodeIn;
                                    _smsCentreModel.pIsVoid = _result.wTransferTranType == TransferTranType.VOID.ToString() ? "Y" : "N";
                                    _smsCentreModel.wTelebetWalletRowID = _result.wTelebetWalletRowID;
                                    _smsCentreModel.pFlowCd = _result.wFlowCd;

                                    smsCentreModelList.Add(_smsCentreModel);
                                }
                            }
                        }

                        if (_result.wTransferType == TransferType.CAPITAL.ToString() && _result.wType == "H") {
                            foreach (SetTransferCentreSMSModel _tmpResult in pTransferCentreLst) {
                                if (_result.wTranAgentCodeIn == _tmpResult.wTranAgentCodeIn
                                    && ((_result.wTranType ?? "VOID").EndsWith("R") || _result.wTransferTranType == TransferTranType.VOID.ToString())
                                ) {
                                    _excludeTranIDLst.Add((long)_tmpResult.RowID);
                                }
                            }
                        }
                    }
                    //if (holdCardCount < 1) {
                    if ((_result.wTransferType == TransferType.IOU.ToString() || _result.wTransferType == TransferType.SPIOU.ToString())
                        && ((_result.wTranType ?? "VOID").EndsWith("R") || _result.wTransferTranType == TransferTranType.VOID.ToString())) {
                        _smsModel.pRowIDList = _IOURowIDLst;
                        smsModelList.Add(_smsModel);
                    } else if (_result.wTransferType == TransferType.IOU.ToString() || _result.wTransferType == TransferType.SPIOU.ToString()) {
                        smsModelList.Add(_smsModel);
                    }
                    //}
                }
            }

            //if (_SMSType != SMSTemplateType.NULL) {
            //    ProcessSMS(smsModelList, _smsResultList);
            //}
            if (smsModelList.Count > 0 || smsCentreModelList.Count > 0)
                ProcessSMS(smsModelList, _smsResultList, smsCentreModelList);

            if (_ChipBCSAgentLst.Count > 0) {
                BaseRepository _repository = new BaseRepository();

                GetUsrSMSTel_CountTelRp _rtn = _repository.GetUsrSMSTel_CountTel(new GetUsrSMSTel_CountTelRt() {
                    pTranAgentList = _ChipBCSAgentLst.ToArray()
                    , pUserLineGrp = LoginInfo.wLineGrp
                });
                string SMSNoticeMsg = "";
                if (_rtn.wLst != null) {
                    foreach (GetUsrSMSTel_CountTelResult item in _rtn.wLst.Where(q => q.wTelCount == 0 && q.wExcludeSMSNotice == 'N')) {
                        SMSNoticeMsg += string.Format(Lang.global_msgSMSNotice, item.wAgentCode_Old) + "\r\n";
                    }
                    if (SMSNoticeMsg != "") {
                        CreatePopup(typeof(View.Popup.PopupMessageConfirmView), "", new MessageModel() {
                            dialogType = DialogType.Warning
                                    , pMessage = SMSNoticeMsg
                        });
                    }
                        //ShowMessage(DialogType.PopupInfo, SMSNoticeMsg, 6, false, Lang.global_msgInformationHeader);
                }
            }
        }

        public async void SendExchangeSMS(string wGuid, string pViewModel = "") {
            string _SMSType = "";
            List<long> _TranRowIDLst = new List<long>();
            List<long> _IOURowIDLst = new List<long>();
            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();
            Share.Models.SMS.SetSMSModel _tmpSMSModel = new Share.Models.SMS.SetSMSModel();
            List<GetTransferAllTranResult> transferAllTranLst = new List<GetTransferAllTranResult>();
            GetByGUIDRt pRt = new GetByGUIDRt() { pGuid = wGuid };
            GetTransferAllTranRp _u = await _repository.GetTransferAllTranAsync(pRt);
            List<AgentListRt> _ChipBCSAgentLst = new List<AgentListRt>() { };
            decimal chipBAmt = decimal.Zero;
            if (_u.wLst.Any()) {
                transferAllTranLst = _u.wLst.ToList();
                List<long> _excludeTranIDLst = new List<long>();
                foreach (GetTransferAllTranResult _result in transferAllTranLst) {
                    chipBAmt = decimal.Zero;
                    long _RowIDForSetSMS = (long)_result.RowID;
                    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                    if (!_excludeTranIDLst.Contains(_RowIDForSetSMS)) {
                        //IOU
                        if (_result.wTransferType == TransferType.IOU.ToString()) {
                            if (_result.wTranType.EndsWith("R")) {
                                _SMSType = SMSTemplateType.SMS_IOURTN;
                                _IOURowIDLst.Add(_RowIDForSetSMS);
                            } else {
                                _SMSType = SMSTemplateType.SMS_IOU;
                            }
                        }//存卡, 存單
                        else if (_result.wTransferType == TransferType.CHIP.ToString()) {
                            if (pViewModel == "CashTransferDtlViewModel")
                                _SMSType = SMSTemplateType.SMS_STORE_CRM_CASHTRANSFER;
                            else if (pViewModel == "CashTransferRefundLstViewModel")
                                _SMSType = SMSTemplateType.SMS_STORE_CRM_CASHTRANSFER_REFUND;
                            else if (pViewModel == "SettleInstant")
                                _SMSType = SMSTemplateType.SMS_STORE;
                            else
                                _SMSType = SMSTemplateType.SMS_BPLAY_SETTLEPROCESS;
                            if (_result.wIsInternal == "N") {
                                foreach (GetTransferAllTranResult _tmpResult in transferAllTranLst) {
                                    if (_result.wAgentCodeIn == _tmpResult.wAgentCodeIn
                                        //BPlay 結算同agent 存取會以一條訊息出 所以Type B不用同TranType
                                        && ((_result.wTranType == _tmpResult.wTranType && _tmpResult.wType == "I") || _tmpResult.wType == "B")
                                        && _result.wCurrCode == _tmpResult.wCurrCode
                                        && _result.wTransferType == _tmpResult.wTransferType) {
                                        //if (_tmpResult.wIsInternal == "N") {  //ref EXEC [spq].[GetTransferAllTran] '20171108185723780_3400_TBE' < 內部數唔平,引致SMS 出現問題
                                        _TranRowIDLst.Add((long)_tmpResult.RowID);
                                        _excludeTranIDLst.Add((long)_tmpResult.RowID);
                                        //}
                                        if (_tmpResult.wType == "B") {
                                            chipBAmt = chipBAmt + ((_tmpResult.wAmount ?? 0) * ((_tmpResult.wTranType == "CS") ? 1 : -1));
                                        }
                                        if (_tmpResult.wTranType == "CS" && _tmpResult.wType == "B") {
                                            _ChipBCSAgentLst.Add(new AgentListRt() { wAgentCodeIn = _tmpResult.wAgentCodeIn });
                                        }
                                    }
                                }
                                _smsModel.pRowIDList = _TranRowIDLst;
                                _TranRowIDLst = new List<long>();
                            }
                        } else if (_result.wTransferType == TransferType.CAPITAL.ToString() && _result.wType != "H")
                            _SMSType = SMSTemplateType.SMS_CAPITAL;
                        else if (_result.wTransferType == TransferType.SPIOU.ToString()) {
                            if (_result.wTranType != "TSR" && _result.wTranType != "TSO" && _result.wTranType != "CWR" && _result.wTranType != "CWO" && !_result.wTranType.Contains("O") && SysInfo.GetLoginInfoCtrlParam("IS_ENABLE_SMS_SPECIALIOU") == "Y") {
                                if (_result.wType == "F") {
                                    _SMSType = SMSTemplateType.SMS_IOURTN_FOREIGN;
                                } else {
                                    _SMSType = SMSTemplateType.SMS_IOURTN_OPERATE;
                                }
                                _IOURowIDLst.Add(_RowIDForSetSMS);
                            }
                        } else if (_result.wTransferType == TransferType.CUSTCHIP.ToString()) {
                            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SCMV3", "") == "Y") {
                                _SMSType = SMSTemplateType.SMS_SCMV3_CUSTSTORE;
                            } else {
                                _SMSType = SMSTemplateType.SMS_CUSTSTORE;
                            }
                        }

                        _smsModel.RowID = _RowIDForSetSMS;
                        _smsModel.pGuid = wGuid;
                        _smsModel.SMSType = _SMSType;
                        _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                        _smsModel.ActionType = 'I';
                        _smsModel.pUpdBy = UpdateUserRid;

                        if (_result.wTransferType == TransferType.IOU.ToString() && _result.wTranType.EndsWith("R")) {
                            _tmpSMSModel = _smsModel;
                        }
                        //else if (_result.wTransferType == TransferType.CHIP.ToString() && _result.wType == "B" && _result.wTranType == "CS") {
                        //    _tmpSMSModel = _smsModel;
                        //} 
                        else {
                            if (_result.wTransferType == TransferType.CHIP.ToString()) {
                                if (_result.wIsInternal == "N" && (_result.wType != "B" || (_result.wType == "B" && chipBAmt != 0)))
                                    smsModelList.Add(_smsModel);
                                if (_result.wTranType == "CS" && _result.wType == "B") {
                                    _ChipBCSAgentLst.Add(new AgentListRt() { wAgentCodeIn = _result.wAgentCodeIn });
                                }
                            } else {
                                if (_result.wType != "H")
                                    smsModelList.Add(_smsModel);
                                if (_result.wTranType == "CS" && _result.wType == "B") {
                                    _ChipBCSAgentLst.Add(new AgentListRt() { wAgentCodeIn = _result.wAgentCodeIn });
                                }
                            }
                        }
                        //    _smsList.AddRange(_sms.wData);
                    }
                }
                if (_IOURowIDLst.Count > 0) {
                    _tmpSMSModel.pRowIDList = _IOURowIDLst;
                    smsModelList.Add(_tmpSMSModel);
                }

                if (!string.IsNullOrEmpty(_SMSType)) {
                    BaseSetSMS(smsModelList);
                }

                if (_ChipBCSAgentLst.Count > 0) {
                    BaseRepository _repository = new BaseRepository();

                    GetUsrSMSTel_CountTelRp _rtn = _repository.GetUsrSMSTel_CountTel(new GetUsrSMSTel_CountTelRt() {
                        pTranAgentList = _ChipBCSAgentLst.ToArray()
                        , pUserLineGrp = LoginInfo.wLineGrp
                    });
                    string SMSNoticeMsg = "";
                    if (_rtn.wLst != null) {
                        foreach (GetUsrSMSTel_CountTelResult item in _rtn.wLst.Where(q => q.wTelCount == 0 && q.wExcludeSMSNotice == 'N')) {
                            SMSNoticeMsg += string.Format(Lang.global_msgSMSNotice, item.wAgentCode_Old) + "\r\n";
                        }
                        if (SMSNoticeMsg != "") {
                            CreatePopup(typeof(View.Popup.PopupMessageConfirmView), "", new MessageModel() {
                                dialogType = DialogType.Warning
                                        , pMessage = SMSNoticeMsg
                            });
                        }
                        //ShowMessage(DialogType.PopupInfo, SMSNoticeMsg, 6, false, Lang.global_msgInformationHeader);
                    }
                }
            }
        }

        public void CheckSMSNotice(List<string> agentList) {
            List<AgentListRt> _ChipBCSAgentLst = new List<AgentListRt>();
            foreach (string agentCodeIn in agentList) {
                _ChipBCSAgentLst.Add(new AgentListRt() { wAgentCodeIn = agentCodeIn });
            }
            if (_ChipBCSAgentLst.Count > 0) {
                BaseRepository _repository = new BaseRepository();

                GetUsrSMSTel_CountTelRp _rtn = _repository.GetUsrSMSTel_CountTel(new GetUsrSMSTel_CountTelRt() {
                    pTranAgentList = _ChipBCSAgentLst.ToArray()
                    , pUserLineGrp = LoginInfo.wLineGrp
                });
                string SMSNoticeMsg = "";
                if (_rtn.wLst != null) {
                    foreach (GetUsrSMSTel_CountTelResult item in _rtn.wLst.Where(q => q.wTelCount == 0 && q.wExcludeSMSNotice == 'N')) {
                        SMSNoticeMsg += string.Format(Lang.global_msgSMSNotice, item.wAgentCode_Old) + "\r\n";
                    }
                    if (SMSNoticeMsg != "") {
                        CreatePopup(typeof(View.Popup.PopupMessageConfirmView), "", new MessageModel() {
                            dialogType = DialogType.Warning
                                    , pMessage = SMSNoticeMsg
                        });
                    }
                    //ShowMessage(DialogType.PopupInfo, SMSNoticeMsg, 6, false, Lang.global_msgInformationHeader);
                }
            }
        }

        public void ProcessSMS(List<Share.Models.SMS.SetSMSModel> pSMSModelList, List<object> pSMSResultList, List<Share.Models.SMS.SetSMSCentreModel> pSMSCentreModelList = null) {
            if (pSMSModelList == null)
                pSMSModelList = new List<Share.Models.SMS.SetSMSModel>();
            if (pSMSCentreModelList == null)
                pSMSCentreModelList = new List<Share.Models.SMS.SetSMSCentreModel>();
            Task.Run(async () => {
                await Task.Delay(1);

                string _taskKey = Variable.Get_IncrementTaskKey("SMS");
                string _smsTypeStr = "";
                if (pSMSModelList.Select(s => s.SMSType).Distinct().Count() == 1) {
                    List<string> _smsStrList = SMSTypeLst.Options.Where(w => w.Key == pSMSModelList.Select(s => s.SMSType).Distinct().FirstOrDefault().ToString()).Select(s => s.Title).ToList();

                    if (_smsStrList.Any()) {
                        _smsTypeStr = _smsStrList.FirstOrDefault();
                        if (!string.IsNullOrEmpty(_smsTypeStr)) {
                            _smsTypeStr = "(" + _smsTypeStr + ")";
                        }
                    }
                }

                SetTaskInProgress(true, "SMS", _taskKey, "SMS" + _smsTypeStr + Lang.global_txtPreparing, true, null, "", "", null);

                SMS.ViewModel.SMSProcess _sms = new SMS.ViewModel.SMSProcess();
                if (pSMSModelList.Count > 0)
                    pSMSResultList.AddRange(_sms.SetTransferSMS(pSMSModelList));
                if (pSMSCentreModelList.Count > 0) {
                    pSMSResultList.AddRange(_sms.SetTransferSMSCentre(pSMSCentreModelList));
                }

                List<FieldModel> _fieldModelList = new List<FieldModel>() {
                    new FieldModel() { ID = "wAgentCode", Name = Lang.global_txtAgent },
                    new FieldModel() { ID = "wTelNo", Name = Lang.global_txtTelNo },
                    new FieldModel() { ID = "wMessage", Name = Lang.global_txtSMS, DataTemplate_Name = "Template_wMessage" }
                };

                SetTaskInProgress(false, "SMS", _taskKey, Lang.global_txtAlreadySent + "SMS" + _smsTypeStr, true,
                  new ModelBase() {
                      bData = new SMSResultModel() {
                          FieldModelList = _fieldModelList,
                          SMSDataList = pSMSResultList
                      }
                  }, "RollsMary.Base.dll", "RollsMary.Base.View.Popup.PopupSMSOperationView", null
                );
            });
        }

        //public async void SendSMSCentre(string wGuid) {
        public void SendSMSCentre(string wGuid) {
            List<SetTransferCentreSMSModel> pTransferCentreLst = new List<SetTransferCentreSMSModel>();

            List<GetTransferAllTranResult> transferAllTranLst = new List<GetTransferAllTranResult>();
            GetByGUIDRt pRt = new GetByGUIDRt() { pGuid = wGuid };
            //GetTransferAllTranRp _u = await _repository.GetTransferAllTranAsync(pRt);
            GetTransferAllTranRp _u = _repository.GetTransferAllTran(pRt);

            if (_u.wLst.Any()) {
                transferAllTranLst = _u.wLst.ToList();
                foreach (GetTransferAllTranResult _result in transferAllTranLst) {
                    SetTransferCentreSMSModel _tmp = _result.CastWithPropertyNames<SetTransferCentreSMSModel>();

                    _tmp.wTranAgentCodeIn = _result.wAgentCodeIn;
                    _tmp.wTransferTranType = _result.wIsVoid == 'Y' ? TransferTranType.VOID.ToString() : "";
                    _tmp.wIsInternalTran = char.Parse(_result.wIsInternal);

                    pTransferCentreLst.Add(_tmp);
                }

                SendSMSCentre(wGuid, pTransferCentreLst);
            }
        }
    }
}
