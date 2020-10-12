using Newtonsoft.Json;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.SMS.Service;
using RollsMary.SMS.SMSService;
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace RollsMary.SMS.ViewModel {
    public class SMSProcess {
        public SMSRepository __repository = new SMSRepository();
        public SMSOperateDbRepository __opDbRepository = new SMSOperateDbRepository();
        public List<object> SetTransferSMS(List<Share.Models.SMS.SetSMSModel> setSMSList) {
            List<object> _smsList = new List<object>();
            foreach (Share.Models.SMS.SetSMSModel _result in setSMSList) {

                SetTransferSMSRt _smsRt = new SetTransferSMSRt();

                _smsRt = GenSetTransferSMSRt(_result);

                SetTransferSMSRp _sms = __repository.SetTransferSMS(_smsRt);
                if (string.IsNullOrEmpty(_sms.msg) || _sms.msg == "OK") {
                    _smsList.AddRange(_sms.wData);

                    if (_result.pSMSRecoveryModel != null && !string.IsNullOrEmpty(_result.pSMSRecoveryModel?.wJsonRequest)) {
                        SetSMSRecoveryRt pRt = new SetSMSRecoveryRt();
                        List<GetSMSRecoveryResult> setLst = new List<GetSMSRecoveryResult>();

                        GetSMSRecoveryResult data = new GetSMSRecoveryResult() {
                            RowID = _result.pSMSRecoveryModel.RowID,
                            wJsonRequest = _result.pSMSRecoveryModel.wJsonRequest,
                            wJsonContent = _result.pSMSRecoveryModel.wJsonContent,
                            wReferRid = _result.pSMSRecoveryModel.wReferRid,
                            wType = _result.pSMSRecoveryModel.wType,
                            wIsRecovered = 'Y',
                            wCurDateTime = _result.pSMSRecoveryModel.wCurDateTime,
                            wRecoverDateTime = DateTime.UtcNow.AddHours(8),
                            RecordState = "U"
                        };

                        setLst.Add(data);

                        pRt.pData = setLst.ToArray();

                        __repository.SetSMSRecovery(pRt);
                    }

                } else {
                    throw new Exception(_sms.msg);
                }
            }

            //var gridview = new GridView();
            //gridview.Columns.Add(new GridViewColumn { Header = "", DisplayMemberBinding = new Binding("wMessage") });
            //CreatePopup_List(new PopupListModel() {
            //    pView = gridview,
            //    pDataSet = _smsList,
            //    pTitle = Lang.action_SMS_type
            //});
            return _smsList;
        }

        /// <summary>
        /// 營運Db用到
        /// </summary>
        /// <param name="setSMSList"></param>
        /// <returns></returns>
        public List<object> SetTransferSMSOperate(List<Share.Models.SMS.SetSMSModel> setSMSList, List<long> ratioChgCompIDLst = null, List<long> delCompRIDLst = null, bool pIsResend = false, bool pIsSMSPreview = false) {
            List<object> _smsList = new List<object>();
            foreach (Share.Models.SMS.SetSMSModel _result in setSMSList) {
                string _SMSType = _result.SMSType;
                long _RowIDForSetSMS = (long)_result.RowID;
                SMSOperateDbService.SetTransferSMSRt _smsRt = new SMSOperateDbService.SetTransferSMSRt();
                _smsRt.pRowID = _RowIDForSetSMS;
                _smsRt.pSMSType = _result.SMSType;
                _smsRt.pSMSDb = _result.pSMSDb;
                _smsRt.bMainCompNo = LoginInfo.wCompMainNo;
                _smsRt.bActionType = 'I';
                _smsRt.pAgentCodeIn = _result.wAgentCodeIn;
                _smsRt.pDate = _result.pDate;
                _smsRt.pTelNo = _result.pTelNo;
                _smsRt.pCurrCode = _result.wCurrCode;
                _smsRt.pData = _result.pData;
                _smsRt.pAgentUpdateModel = _result.pAgnetUpdateModel;
                _smsRt.pOperateCustStatusModel = _result.pOperateCustStatusModel;
                _smsRt.pCompNo = LoginInfo.wCompNo;
                _smsRt.pCageCodeIn = LoginInfo.wCageCodeIn;
                _smsRt.pCageCName = LoginInfo.wLineGrpCompCName;
                _smsRt.pCageEName = LoginInfo.wLineGrpCompEName;
                _smsRt.pLineGrp = LoginInfo.wLineGrp;
                _smsRt.pUpdBy = _result.pUpdBy;
                // _smsRt.pSMSSettleTranModel = _result.pSMSSettleTranModel;
                _smsRt.pSettleTranNo = _result.pSettleTranNo;
                _smsRt.pSendUpAgent = _result.pSendUpAgent;
                _smsRt.pRollTranID = _result.pRollTranID;
                _smsRt.pRefNoBPlay = _result.pRefNoBPlay;
                _smsRt.pIOUCompNo = _result.pIOUCompNo;
                _smsRt.pGuid = _result.pGuid;
                _smsRt.pRolling = _result.pRolling;
                _smsRt.pExtNo = _result.pExtNo;
                _smsRt.pPreviewMode = _result.pPreviewMode;
                _smsRt.pNotSendMode = _result.pNotSendSMS;
                _smsRt.wShift = LoginInfo.wInputShift;
                _smsRt.wIsVoid = _result.pIsVoid ?? "N";
                _smsRt.pRatioChgCompIDLst = ratioChgCompIDLst == null ? null : ratioChgCompIDLst.ToArray();
                _smsRt.pDelCompRIDLst = delCompRIDLst == null ? null : delCompRIDLst.ToArray();
                _smsRt.pSectionNo = _result.pSectionNo;
                _smsRt.pIsUpdateRatio = _result.pIsUpdateRatio;
                if (_result.pRowIDList != null)
                    _smsRt.pRowIDList = _result.pRowIDList.ToArray();
                SMSOperateDbService.SetTransferSMSRp _sms = __opDbRepository.SetTransferSMS(_smsRt, pIsResend, pIsSMSPreview);
                if (string.IsNullOrEmpty(_sms.msg) || _sms.msg == "OK") {
                    _smsList.AddRange(_sms.wData);
                } else {
                    throw new Exception(_sms.msg);
                }
            }

            return _smsList;
        }

        /// <summary>
        /// 營運Db用到
        /// </summary>
        /// <param name="setSMSList"></param>
        /// <returns></returns>
        public async Task<List<object>> SetTransferSMSOperateAsync(List<Share.Models.SMS.SetSMSModel> setSMSList, List<long> ratioChgCompIDLst = null, List<long> delCompRIDLst = null, bool pIsResend = false, bool pIsSMSPreview = false) {
            List<object> _smsList = new List<object>();
            foreach (Share.Models.SMS.SetSMSModel _result in setSMSList) {
                string _SMSType = _result.SMSType;
                long _RowIDForSetSMS = (long)_result.RowID;
                SMSOperateDbService.SetTransferSMSRt _smsRt = new SMSOperateDbService.SetTransferSMSRt();
                _smsRt.pRowID = _RowIDForSetSMS;
                _smsRt.pSMSType = _result.SMSType;
                _smsRt.pSMSDb = _result.pSMSDb;
                _smsRt.bMainCompNo = LoginInfo.wCompMainNo;
                _smsRt.bActionType = 'I';
                _smsRt.pAgentCodeIn = _result.wAgentCodeIn;
                _smsRt.pDate = _result.pDate;
                _smsRt.pTelNo = _result.pTelNo;
                _smsRt.pCurrCode = _result.wCurrCode;
                _smsRt.pData = _result.pData;
                _smsRt.pAgentUpdateModel = _result.pAgnetUpdateModel;
                _smsRt.pOperateCustStatusModel = _result.pOperateCustStatusModel;
                _smsRt.pCompNo = LoginInfo.wCompNo;
                _smsRt.pCageCodeIn = LoginInfo.wCageCodeIn;
                _smsRt.pCageCName = LoginInfo.wLineGrpCompCName;
                _smsRt.pCageEName = LoginInfo.wLineGrpCompEName;
                _smsRt.pLineGrp = LoginInfo.wLineGrp;
                _smsRt.pUpdBy = _result.pUpdBy;
                // _smsRt.pSMSSettleTranModel = _result.pSMSSettleTranModel;
                _smsRt.pSettleTranNo = _result.pSettleTranNo;
                _smsRt.pSendUpAgent = _result.pSendUpAgent;
                _smsRt.pRollTranID = _result.pRollTranID;
                _smsRt.pRefNoBPlay = _result.pRefNoBPlay;
                _smsRt.pIOUCompNo = _result.pIOUCompNo;
                _smsRt.pGuid = _result.pGuid;
                _smsRt.pRolling = _result.pRolling;
                _smsRt.pExtNo = _result.pExtNo;
                _smsRt.pPreviewMode = _result.pPreviewMode;
                _smsRt.pNotSendMode = _result.pNotSendSMS;
                _smsRt.wShift = LoginInfo.wInputShift;
                _smsRt.wIsVoid = _result.pIsVoid ?? "N";
                _smsRt.pRatioChgCompIDLst = ratioChgCompIDLst == null ? null : ratioChgCompIDLst.ToArray();
                _smsRt.pDelCompRIDLst = delCompRIDLst == null ? null : delCompRIDLst.ToArray();
                _smsRt.pSectionNo = _result.pSectionNo;
                _smsRt.pIsUpdateRatio = _result.pIsUpdateRatio;
                if (_result.pRowIDList != null)
                    _smsRt.pRowIDList = _result.pRowIDList.ToArray();
                SMSOperateDbService.SetTransferSMSRp _sms = await __opDbRepository.SetTransferSMSAsync(_smsRt, pIsResend, pIsSMSPreview);
                if (string.IsNullOrEmpty(_sms.msg) || _sms.msg == "OK") {
                    _smsList.AddRange(_sms.wData);
                } else {
                    throw new Exception(_sms.msg);
                }
            }

            return _smsList;
        }

        public List<object> SetTransferSMSCentre(List<Share.Models.SMS.SetSMSCentreModel> setSMSList) {
            List<object> _smsList = new List<object>();
            foreach (Share.Models.SMS.SetSMSCentreModel _result in setSMSList) {
                string _SMSType = _result.SMSType;
                long _RowIDForSetSMS = (long)_result.RowID;
                SetTransferSMSCentreRt _smsRt = new SetTransferSMSCentreRt();
                _smsRt.pSMSType = _result.SMSType;
                _smsRt.bMainCompNo = LoginInfo.wCompMainNo;
                _smsRt.bActionType = 'I';
                _smsRt.pAgentCodeIn = _result.wAgentCodeIn;
                _smsRt.pCompNo = LoginInfo.wCompNo;
                _smsRt.pLocation = LoginInfo.wLocation;
                _smsRt.pCageCodeIn = LoginInfo.wCageCodeIn;
                _smsRt.pCageCName = LoginInfo.wLineGrpCompCName;
                _smsRt.pCageEName = LoginInfo.wLineGrpCompEName;
                _smsRt.pLineGrp = LoginInfo.wLineGrp;
                _smsRt.pUpdBy = _result.pUpdBy;
                _smsRt.pGuid = _result.pGuid;
                _smsRt.pPreviewMode = _result.pPreviewMode;
                _smsRt.pNotSendMode = _result.pNotSendSMS;
                _smsRt.pShift = LoginInfo.wInputShift;
                _smsRt.pIsVoid = _result.pIsVoid;
                _smsRt.pTelebetWalletRowID = _result.wTelebetWalletRowID;
                _smsRt.pFlowCd = _result.pFlowCd;
                SetTransferSMSRp _sms = new SetTransferSMSRp();
                _sms = __repository.SetTransferSMSCentre(_smsRt);
                if (string.IsNullOrEmpty(_sms.msg) || _sms.msg == "OK") {
                    _smsList.AddRange(_sms.wData);
                } else {
                    throw new Exception(_sms.msg);
                }
            }

            //var gridview = new GridView();
            //gridview.Columns.Add(new GridViewColumn { Header = "", DisplayMemberBinding = new Binding("wMessage") });
            //CreatePopup_List(new PopupListModel() {
            //    pView = gridview,
            //    pDataSet = _smsList,
            //    pTitle = Lang.action_SMS_type
            //});
            return _smsList;
        }

        public List<object> SetTransferSMSCRM(List<Share.Models.SMS.SetSMSModel> setSMSList) {
            List<object> _smsList = new List<object>();
            foreach (Share.Models.SMS.SetSMSModel _result in setSMSList) {
                string _SMSType = _result.SMSType;
                long _RowIDForSetSMS = (long)_result.RowID;
                SetTransferSMSCRMRt _smsRt = new SetTransferSMSCRMRt();
                _smsRt.pRowID = _RowIDForSetSMS;
                _smsRt.pSMSType = _result.SMSType;
                _smsRt.pSMSDb = _result.pSMSDb;
                _smsRt.bMainCompNo = LoginInfo.wCompMainNo;
                _smsRt.bActionType = 'I';
                _smsRt.pAgentCodeIn = _result.wAgentCodeIn;
                _smsRt.pDate = _result.pDate;
                _smsRt.pTelNo = _result.pTelNo;
                _smsRt.pCurrCode = _result.wCurrCode;
                _smsRt.pData = _result.pData;
                _smsRt.pAgentUpdateModel = _result.pAgnetUpdateModel;
                _smsRt.pOperateCustStatusModel = _result.pOperateCustStatusModel;
                _smsRt.pCompNo = LoginInfo.wCompNo;
                _smsRt.pCageCodeIn = LoginInfo.wCageCodeIn;
                _smsRt.pCageCName = LoginInfo.wLineGrpCompCName;
                _smsRt.pCageEName = LoginInfo.wLineGrpCompEName;
                _smsRt.pLineGrp = LoginInfo.wLineGrp;
                _smsRt.pUpdBy = _result.pUpdBy;
                // _smsRt.pSMSSettleTranModel = _result.pSMSSettleTranModel;
                _smsRt.pSettleTranNo = _result.pSettleTranNo;
                _smsRt.pSendUpAgent = _result.pSendUpAgent;
                _smsRt.pRollTranID = _result.pRollTranID;
                _smsRt.pRefNoBPlay = _result.pRefNoBPlay;
                _smsRt.pIOUCompNo = _result.pIOUCompNo;
                _smsRt.pGuid = _result.pGuid;
                _smsRt.pRolling = _result.pRolling;
                _smsRt.pExtNo = _result.pExtNo;
                _smsRt.pPreviewMode = _result.pPreviewMode;
                _smsRt.pNotSendMode = _result.pNotSendSMS;
                _smsRt.wShift = LoginInfo.wInputShift;
                _smsRt.wIsVoid = _result.pIsVoid ?? "N";
                _smsRt.bLang = _result.pLangCd;

                if (_result.pRowIDList != null)
                    _smsRt.pRowIDList = _result.pRowIDList.ToArray();
                SetTransferSMSRp _sms = __repository.SetTransferSMSCRM(_smsRt);
                if (string.IsNullOrEmpty(_sms.msg) || _sms.msg == "OK") {
                    _smsList.AddRange(_sms.wData);
                } else {
                    throw new Exception(_sms.msg);
                }
            }

            return _smsList;
        }

        private string _u = "";

        public async Task<string> SendSMS(Share.Models.SMS.SetProcessSMSModel _rt) {
            _u = await __repository.SetProcessSMS(_rt);
            return _u;
        }

        public async Task<string> SendSMSOperate(Share.Models.SMS.SetProcessSMSModel _rt) {
            _u = await __opDbRepository.SetProcessSMS(_rt);
            return _u;
        }

        public async void SendSMSRepository(Share.Models.SMS.SetProcessSMSModel _rt) {
            //SetProcessSMSRt _rt = new SetProcessSMSRt() {
            //    pDataSMS = __eSMSLst.ToArray(),
            //    pDataSMSMsg = __smsMsgLst.ToArray(),
            //    pMainCompNo = LoginInfo.wCompNo,
            //};

            _u = await __repository.SetProcessSMS(_rt);
        }

        public void GetMonthlyInterest_MissingSMS(string pYearMth, long? pUpdBy) {
            GetMonthlyInterest_MissingSMSRt _pRt = new GetMonthlyInterest_MissingSMSRt();
            _pRt.pYearMth = pYearMth;
            _pRt.pCompNo = LoginInfo.wCompNo;
            _pRt.pCageCodeIn = LoginInfo.wCageCodeIn;
            _pRt.pCageCName = LoginInfo.wLineGrpCompCName;
            _pRt.pCageEName = LoginInfo.wLineGrpCompEName;
            _pRt.pLineGrp = LoginInfo.wLineGrp;
            _pRt.pUpdBy = pUpdBy;
            _pRt.wShift = LoginInfo.wInputShift;
            _pRt.pSMSType = SMSTemplateType.SMS_STORE;
            __repository.GetMonthlyInterest_MissingSMS(_pRt);
        }

        private SetTransferSMSRt GenSetTransferSMSRt(Share.Models.SMS.SetSMSModel model) {
            string _SMSType = model.SMSType;
            long _RowIDForSetSMS = (long)model.RowID;
            SetTransferSMSRt _smsRt = new SetTransferSMSRt();

            if (model.pSMSRecoveryModel != null && !string.IsNullOrEmpty(model.pSMSRecoveryModel?.wJsonRequest)) {
                _smsRt = JsonConvert.DeserializeObject<SetTransferSMSRt>(model.pSMSRecoveryModel.wJsonRequest);
                _smsRt.pSMSRecoveryModel = model.pSMSRecoveryModel;
            } else {
                _smsRt.pRowID = _RowIDForSetSMS;
                _smsRt.pSMSType = model.SMSType;
                _smsRt.pSMSDb = model.pSMSDb;
                _smsRt.bMainCompNo = LoginInfo.wCompMainNo;
                _smsRt.bActionType = 'I';
                _smsRt.pAgentCodeIn = model.wAgentCodeIn;
                _smsRt.pDate = model.pDate;
                _smsRt.pTelNo = model.pTelNo;
                _smsRt.pCurrCode = model.wCurrCode;
                _smsRt.pData = model.pData;
                _smsRt.pAgentUpdateModel = model.pAgnetUpdateModel;
                _smsRt.pOperateCustStatusModel = model.pOperateCustStatusModel;
                _smsRt.pCompNo = LoginInfo.wCompNo;
                _smsRt.pLocation = LoginInfo.wLocation;
                _smsRt.pCageCodeIn = LoginInfo.wCageCodeIn;
                _smsRt.pCageCName = LoginInfo.wLineGrpCompCName;
                _smsRt.pCageEName = LoginInfo.wLineGrpCompEName;
                _smsRt.pLineGrp = LoginInfo.wLineGrp;
                _smsRt.pUpdBy = model.pUpdBy;
                // _smsRt.pSMSSettleTranModel = model.pSMSSettleTranModel;
                _smsRt.pSettleTranNo = model.pSettleTranNo;
                _smsRt.pSendUpAgent = model.pSendUpAgent;
                _smsRt.pRollTranID = model.pRollTranID;
                _smsRt.pRefNoBPlay = model.pRefNoBPlay;
                _smsRt.pIOUCompNo = model.pIOUCompNo;
                _smsRt.pGuid = model.pGuid;
                _smsRt.pRolling = model.pRolling;
                _smsRt.pExtNo = model.pExtNo;
                _smsRt.pPreviewMode = model.pPreviewMode;
                _smsRt.pNotSendMode = model.pNotSendSMS;
                _smsRt.wShift = LoginInfo.wInputShift;
                _smsRt.wIsVoid = model.pIsVoid ?? "N";
                _smsRt.wActionType = model.ActionType;
                //Out store limit
                _smsRt.pToAgentCodeIn = model.pToAgentCodeIn;
                _smsRt.pAuthBy = model.pAuthBy;
                _smsRt.pStoreAmt = model.pStoreAmt;
                _smsRt.pResult = model.pResult;
                _smsRt.pTranType = model.pTranType;
                _smsRt.pRemark = model.pRemark;
                _smsRt.pPrevStatus = model.pPrevStatus;
                _smsRt.pCustWinLossDiffStr = model.pCustWinLossDiffStr;
                _smsRt.pSMSFirstRollFollowModel = model.pSMSFirstRollFollowModel;
                _smsRt.pOrgSMSTel = model.pOrgSMSTel != null ? model.pOrgSMSTel.ToArray() : null;
                _smsRt.pSMSAgentFollowUpdModel = model.pSMSAgentFollowUpdModel;
                _smsRt.pSMSIOURejectModel = model.pSMSIOURejectModel;

                _smsRt.pIsAddCapital = model.pIsAddCapital;
                _smsRt.pIsPreStatusAddCap = model.pIsPreStatusAddCap;

                _smsRt.pSMSSpecialAgentCategoryModel = model.pSMSSpecialAgentCategoryModel;
                _smsRt.pTripTableName = model.pTripTableName;
                _smsRt.pResend = model.pResend;
                _smsRt.pFlowCd = model.pFlowCd;
                _smsRt.pRollingCentreCashAmt = model.pRollingCentreCashAmt;
                _smsRt.pSMSExpenseModel = model.pSMSExpenseModel;
                _smsRt.bLang = model.pLangCd;
                if (model.pRowIDList != null)
                    _smsRt.pRowIDList = model.pRowIDList.ToArray();
            }

            return _smsRt;
        }

        public async void SetSMSRecoveryRequestAsync(Share.Models.SMS.SetSMSModel model) {
            SetSMSRecoveryRt pRt = new SetSMSRecoveryRt();
            List<GetSMSRecoveryResult> setLst = new List<GetSMSRecoveryResult>();

            var rt = GenSetTransferSMSRt(model);

            GetSMSRecoveryResult data = new GetSMSRecoveryResult() {
                RowID = 0,
                wJsonRequest = JsonConvert.SerializeObject(rt),
                wJsonContent = "",
                wReferRid = model.RowID,
                wType = model.SMSType,
                wIsRecovered = 'N',
                wCurDateTime = DateTime.UtcNow.AddHours(8),
                wRecoverDateTime = null,
                RecordState = "I"
            };

            setLst.Add(data);

            pRt.pData = setLst.ToArray();

            await __repository.SetSMSRecovery(pRt);
        }
        public async void SetOneTimePassword(string pDialCode, string pTel, string pAgentCodeIn, string pOneTimePassword, long pRequestID) {
            SetOneTimePWRt pRt = new SetOneTimePWRt();

            pRt.pAgentCodeIn = pAgentCodeIn;
            pRt.pCompNo = 95;
            pRt.pDialCode = pDialCode;
            pRt.pOneTimePassword = pOneTimePassword;
            pRt.pRequestID = pRequestID;
            pRt.pTel = pTel;

            await __repository.SetOneTimePassword(pRt);
        }

        public async Task<string> SendBaseSunERPSMSResult(Share.Models.SMS.SetSunERPSMSModel sunERPSMS) {

            SendBaseSunERPSMSResultRt pRt = new SendBaseSunERPSMSResultRt();
            pRt.RowID = sunERPSMS.RowID;
            pRt.CompNo = sunERPSMS.CompNo;
            pRt.SMSType = sunERPSMS.SMSType;
            pRt.ReferRID = sunERPSMS.ReferRID;
            pRt.UUID = sunERPSMS.UUID;
            pRt.JsonRequest = sunERPSMS.JsonRequest;
            pRt.JsonContent = sunERPSMS.JsonContent;
            pRt.RecStatus = sunERPSMS.RecStatus;
            pRt.CrtDT = sunERPSMS.CrtDT;
            pRt.CrtBy = sunERPSMS.CrtBy;
            pRt.UpdDT = sunERPSMS.UpdDT;
            pRt.UpdBy = sunERPSMS.UpdBy;
            pRt.Response = sunERPSMS.Response;
            pRt.Priority = sunERPSMS.Priority;
            pRt.ActionDT = sunERPSMS.ActionDT;

            SendBaseSunERPSMSResultRp _rp = await __repository.SendBaseSunERPSMSResultAsync(pRt);
            return _rp.wResult;
        }
    }
}
