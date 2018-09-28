using RollsMary.Base.BaseService;
using RollsMary.Base.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;

namespace RollsMary.Base.ViewModel {

    public partial class ViewModelBase : GalaSoft.MvvmLight.ViewModelBase, IDisposable {
        Model.TransferCentreModel __pTCM;
        public bool Set_Transfer(ref Model.TransferCentreModel pTCM, bool TryRun) {
            BaseRepository __repository = new BaseRepository();

            long _offlineTranRID = 0; // RollsMary 3.5 Offline
            int _offlineTranMaxSeq = 0; // RollsMary 3.5 Offline
            //string _SMSType = "";

            pTCM.pTM.wMainCompNo = LoginInfo.wCompMainNo;
            pTCM.pTM.wMainCageCodeIn = LoginInfo.wCageMainCodeIn;
            pTCM.pTM.wMainCounter = LoginInfo.wCounterMain;

            pTCM.pTM.wCompNo = pTCM.pTM.wCompNo == 0 ? LoginInfo.wCompNo : pTCM.pTM.wCompNo;
            pTCM.pTM.wCageCodeIn = string.IsNullOrEmpty(pTCM.pTM.wCageCodeIn) ? LoginInfo.wCageCodeIn : pTCM.pTM.wCageCodeIn;
            pTCM.pTM.wCounter = string.IsNullOrEmpty(pTCM.pTM.wCounter) ? LoginInfo.wCounter : pTCM.pTM.wCounter;

            pTCM.pTM.wUpdBy = UpdateUserRid;
            pTCM.pTM.wAuthBy = UpdateAuthRid;
            pTCM.pTM.wAgentCodeIn = __PageAgentCodeIn;
            pTCM.pTM.wCheckGuid = 'Y';

            SetTransferCentreRt _rt = new SetTransferCentreRt();
            _rt.pTransferModel = pTCM.pTM;
            _rt.pTransferModelExtend = pTCM.pTME; // Special Handle for Easybet FundIn
            _rt.pTryRun = TryRun ? 'Y' : 'N'; // Try Run Need to PopUp and Confirm Again
            _rt.pGUID = pTCM.pGUID;
            _rt.bIsOffline = LoginInfo.wIsOffline;

            SetTransferCentreRp _u = Set_TransferCentre(_rt);
            if (_u.ErrCode == 0) {
                pTCM.TransferCentreResult = new ObservableCollection<SetTransferCentreResult>(_u.wLst);
                if (TryRun) {

                    //Try Run then Popup                    
                    return CreatePopup(typeof(View.Popup.PopupTransferCentreView), "TRANSFERCENTRE", pTCM);
                } else {
                    //Real Run then SMS
                    /**/
                    __pTCM = pTCM;
                    List<SetTransferCentreSMSModel> _SetTransferCentreSMSModel = pTCM.TransferCentreResult.Select(s => s.CastWithPropertyNames<Share.Models.SetTransferCentreSMSModel>()).ToList();

                    if (pTCM.pTM.TransferDtl.Any(q => q.wTransferType == TransferType.CHIP && (q.wType == "B" || q.wType == "I"))) {
                        BaseSetOfflineInfo(OFFLINE_TRAN_MAIN_TYPE.CHIPTRAN, OFFLINE_TRAN_METHOD.SETTRANSFERCENTRE, pTCM.pGUID, _rt, 'N', ref _offlineTranRID, ref _offlineTranMaxSeq, pOfflineRIDMappingXML: _u.wOfflineRIDMappingXML);
                    }

                    pTCM.pOfflineTranRID = _offlineTranRID;
                    pTCM.pOfflineTranMaxSeq = _offlineTranMaxSeq;

                    //Task task = new Task(() => { SendSMS(); });
                    //task.Start();
                    try {
                        if (pTCM.pTM.pSendSMS) {
                            if (SysInfo.GetLoginInfoSysParam("IS_USE_SMS_CENTRE", "") == "Y") {
                                SendSMSCentre(pTCM.pGUID, _SetTransferCentreSMSModel, _offlineTranRID, _offlineTranMaxSeq);
                                pTCM.pOfflineTranMaxSeq++;
                            } else
                                SendSMS();
                        }
                        //SendSMSCentre(pTCM.pGUID);
                    } catch (Exception ex) {
                        ShowMessage(DialogType.Error, Lang.txtSendSMSFail);
                    }
                    return true;
                }
            } else {
                //Case ErrCode Not 0
                ShowMessage(DialogType.Error, Lang.global_msgFail + " " + _u.msg);
                return false;
            }
        }

        private void SendSMS() {
            string _SMSType = "";
            List<object> _smsResultList = new List<object>();
            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();
            SMS.ViewModel.SMSProcess sms = new SMS.ViewModel.SMSProcess();
            List<long> _TranRowIDLst = new List<long>();
            List<long> _IOURowIDLst = new List<long>();
            Share.Models.SMS.SetSMSModel _tmpSMSModel = new Share.Models.SMS.SetSMSModel();
            List<long> _excludeTranIDLst = new List<long>();
            //loop TransferCentreResult
            foreach (SetTransferCentreResult _result in __pTCM.TransferCentreResult) {
                long _RowIDForSetSMS = (long)_result.RowID;
                Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                if (!_excludeTranIDLst.Contains(_RowIDForSetSMS) && _result.wTransferTranType != TransferTranType.VOID.ToString()) {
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
                        _SMSType = SMSTemplateType.SMS_STORE;
                        if (_result.wIsInternalTran == 'N') {
                            foreach (SetTransferCentreResult _tmpResult in __pTCM.TransferCentreResult) {
                                if (_result.wTranAgentCodeIn == _tmpResult.wTranAgentCodeIn
                                    && _result.wTranType == _tmpResult.wTranType
                                    && _result.wCurrCode == _tmpResult.wCurrCode
                                    && _result.wTransferType == _tmpResult.wTransferType) {
                                    if (_tmpResult.wIsInternalTran == 'N') {
                                        _TranRowIDLst.Add((long)_tmpResult.RowID);
                                        _excludeTranIDLst.Add((long)_tmpResult.RowID);
                                    }
                                }
                            }
                            _smsModel.pRowIDList = _TranRowIDLst;
                            _TranRowIDLst = new List<long>();
                        }
                    } else if (_result.wTransferType == TransferType.CAPITAL.ToString() && _result.wType != "H")
                        _SMSType = SMSTemplateType.SMS_CAPITAL;
                    else if (_result.wTransferType == TransferType.SPIOU.ToString()) {
                        if (_result.wType == "F")
                            _SMSType = SMSTemplateType.SMS_IOU_FOREIGN;
                        else
                            _SMSType = SMSTemplateType.SMS_IOU_OPERATE;
                        if (_result.wTranType != "TSR" && _result.wTranType != "TSO" && _result.wTranType != "CWR" && _result.wTranType != "CWO" && !_result.wTranType.Contains("O") && SysInfo.GetLoginInfoCtrlParam("IS_ENABLE_SMS_SPECIALIOU") == "Y") {
                            if (_result.wType == "F") {
                                _SMSType = SMSTemplateType.SMS_IOURTN_FOREIGN;
                            } else {
                                _SMSType = SMSTemplateType.SMS_IOURTN_OPERATE;
                            }
                            _IOURowIDLst.Add(_RowIDForSetSMS);
                        }
                    } else if (_result.wTransferType == TransferType.CUSTCHIP.ToString()) {
                        _SMSType = SMSTemplateType.SMS_CUSTSTORE;
                    }

                    _smsModel.RowID = _RowIDForSetSMS;
                    _smsModel.SMSType = _SMSType;
                    _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                    _smsModel.ActionType = 'I';
                    _smsModel.pUpdBy = UpdateUserRid;
                    if ((_result.wTransferType == TransferType.IOU.ToString() || _result.wTransferType == TransferType.SPIOU.ToString()) && _result.wTranType.EndsWith("R")) {
                        _tmpSMSModel = _smsModel;
                    }
                    //else if (_result.wTransferType == TransferType.CHIP.ToString() && _result.wType == "B" && _result.wTranType == "CS") {
                    //    _tmpSMSModel = _smsModel;
                    //} 
                    else {
                        if (_result.wTransferType == TransferType.CHIP.ToString()) {
                            if (_result.wIsInternalTran == 'N')
                                smsModelList.Add(_smsModel);
                        } else {
                            if (_result.wType != "H")
                                smsModelList.Add(_smsModel);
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
                ProcessSMS(smsModelList, _smsResultList);
            }
        }

        private SetTransferCentreRp Set_TransferCentre(SetTransferCentreRt pRt) {
            BaseRepository _repository = new BaseRepository();

            SetTransferCentreRp _rtn = _repository.SetTransferCentre(pRt);
            return _rtn;
        }

        //-----------------------------------------------------------------------------------------------

        public SetTransferCentreRollBackRp Set_TransferCentreRollBack(SetTransferCentreRollBackRt pRt) {
            BaseRepository _repository = new BaseRepository();

            SetTransferCentreRollBackRp _rtn = _repository.SetTransferCentreRollBack(pRt);
            return _rtn;
        }

        public async Task<SetTransferCentreRollBackRp> Set_TransferCentreRollBackAsync(SetTransferCentreRollBackRt pRt) {
            BaseRepository _repository = new BaseRepository();

            SetTransferCentreRollBackRp _rtn = await _repository.SetTransferCentreRollBackAsync(pRt);
            return _rtn;
        }

    }
}