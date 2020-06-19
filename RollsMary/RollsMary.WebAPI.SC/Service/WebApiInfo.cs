using AcsFabric.Data.Helper;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.WebAPI.SC.DataContext;
using RollsMary.WebAPI.SC.DataContext.ApiSCDataContext;
using RollsMary.WebAPI.SC.DataContext.CRMApiSCDataContext;
using RollsMary.WebAPI.SC.DataContext.RequestModel;
using RollsMary.WebAPI.SC.DataContext.Rollsmary_SyncDataContext;
using RollsMary.WebAPI.SC.Models.RequestModel;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Xml.Linq;
using static RollsMary.Share.Global.Variable;
using Newtonsoft.Json;

namespace RollsMary.WebAPI.SC.Service {
    public partial class WebApiInfo {
        public WebApiInfo() {
            // InitSysInfo.Instance.Init();
        }

        private string connectionString = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        private string Rollsmary_SyncconnectionString = ConfigurationManager.ConnectionStrings["RollsMary_syncConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMary_syncConnectionString"].ConnectionString;
        private string CRMConnectionString = ConfigurationManager.ConnectionStrings["CRMConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["CRMConnectionString"].ConnectionString;
        private string SUNERPConnectionString = ConfigurationManager.ConnectionStrings["SUNERPConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPConnectionString"].ConnectionString;
        private string connectionString_api = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;


        private void WriteApiLog(int pCompNo, string pApiName, string pQueryStr, string pPostData, string pTranType, string pSrc, string pResponse, Int64? pReferRID, string pStatus = "O", DateTime? pActionDt = null, string pType = "") {
            int? _errCode = 0;
            string _errMessage = "";
            using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString)) {
                _dc.WriteApiLog(pCompNo, pApiName, pQueryStr, pPostData, pTranType, pSrc, pResponse, 0, pReferRID, pStatus, pActionDt, pType, ref _errCode, ref _errMessage);
            }
        }

        public List<GetAgentByCodeInResult> GetAgentByCodeIn(string pAgentCodeIn) {
            List<GetAgentByCodeInResult> _rtn = new List<GetAgentByCodeInResult>();
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString_api)) {
                    _rtn = _dc.GetAgentByCodeIn(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentByCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<OP_GetSysTable_ByItemCodeResult> OP_GetSysTable_ByItemCode(OP_GetSysTable_ByItemCodeRt pRt, ref string pMsg) {
            List<OP_GetSysTable_ByItemCodeResult> _rtnList = null;
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString_api)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.OP_GetSysTable_ByItemCode(pRt.pItemCode).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetSysTable_ByItemCode", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public void SetPushData_APICall(UpdateStatusModel pModel, SC_GetTelRequestResult pTelRequest, string pMessage = "") {
            using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString)) {
                SetPushData(pModel, pTelRequest, _dc, pMessage);
            }
        }

        private void SetPushData(UpdateStatusModel pModel, SC_GetTelRequestResult pTelRequest, ApiSCDataContext pDc, string pMessage = "") {

            XElement _XML = null;
            string _XMLStr = "";

            //Set ePushData
            List<PushDataDBModel> _lst = new List<PushDataDBModel>();
            PushDataDBModel _data = pModel.GetInsertData();
            _data.wTarget = pTelRequest.wTelExt_In;
            _data.wKey = pModel.guid;
            _data.wDetails = Newtonsoft.Json.JsonConvert.SerializeObject(pModel);
            _data.wStatusCode = pModel.status;
            string _statusMessage = (pModel.status.Length == 3 || new string[] { "1000", "1200" }.Contains(pModel.status)) ? pMessage : (pDc.CISCO_GetLookUpLang("CISCO_STATUS", pModel.status, "zh-TW").Select(s => s.wTitle).FirstOrDefault() ?? "");
            _data.wValue = "STATUS" + "|" + pModel.guid + "|" + pTelRequest.wTelExt_In + "|" + pModel.status + "|" + pModel.pwd + "|" + _statusMessage + "|" + DateTime.Now.ToString(ConstantString.STR_DATETIME);

            _lst.Add(_data);

            _XMLStr = Transform.ToXML(_lst).InnerXml;
            _XML = XElement.Parse(_XMLStr);

            int? _code = -1;
            string _msg = "";
            long? _rsltRID = -1;

            pDc.SetPushData(_XML, 'I', 0, "", ref _code, ref _msg, ref _rsltRID);
        }


        public List<CISCO_GetLookUpLangResult> CISCO_GetLookUpLang(string pType, string pCode, string pLang) {
            List<CISCO_GetLookUpLangResult> _rtnList = new List<CISCO_GetLookUpLangResult>();

            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString)) {
                    _rtnList = _dc.CISCO_GetLookUpLang(pType, pCode, pLang).ToList();

                    return _rtnList;
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("CISCO_GetLookUpLang", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSysTable_ByItemCodeResult> GetSysTable_ByItemCode(GetSysTable_ByItemCodeRt pRt, ref string pMsg) {
            List<GetSysTable_ByItemCodeResult> _rtnList = null;
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSysTable_ByItemCode(pRt.pItemCode).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSysTable_ByItemCode", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public SC_GetAgentIVRResult SC_GetAgentIVR(string pAgentCodeIn) {
            List<SC_GetAgentIVRResult> _rtnList = new List<SC_GetAgentIVRResult>();

            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString)) {
                    _rtnList = _dc.SC_GetAgentIVR(pAgentCodeIn).ToList();

                    if (_rtnList.Count() > 0) {
                        return _rtnList.FirstOrDefault();
                    } else {
                        return null;
                    }

                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SC_GetAgentIVR", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SC_SetRequestIDResult> SC_SetRequestID(string pData, string license_key, string pType, string pProcessType, string pAgentCodeIn, string pAgentCodeIn_Auth, string pReferGuid,
                                            ref int? pErrCode, ref string pMsg) {
            List<SC_SetRequestIDResult> _rtnList = new List<SC_SetRequestIDResult>();
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString)) {
                    _rtnList = _dc.SC_SetRequestID(license_key, pType, pProcessType, pAgentCodeIn, pAgentCodeIn_Auth, pReferGuid, pData, "", ref pErrCode, ref pMsg).ToList();
                }

                WriteApiLog(99, "v1/SetRequestID", pData, "", "I", "SC", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SC_SetRequestID", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public SC_GetRequestResult SC_GetRequest(long pRequestID) {
            List<SC_GetRequestResult> _rtnList = new List<SC_GetRequestResult>();

            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString)) {
                    _rtnList = _dc.SC_GetRequest(pRequestID).ToList();

                    if (_rtnList.Count() > 0) {
                        return _rtnList.FirstOrDefault();
                    } else {
                        return null;
                    }

                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SC_GetRequest", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SC_SetVerifyAllPassResult> SC_SetVerifyAllPass(string pData, string license_key, string pType, long pRequestID, string pOneTimePassword, string pIVRPassword, ref int? pErrCode, ref string pMsg) {
            List<SC_SetVerifyAllPassResult> _rtnList = new List<SC_SetVerifyAllPassResult>();
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString)) {
                    _rtnList = _dc.SC_SetVerifyAllPass(license_key, pType, pRequestID, pOneTimePassword, pIVRPassword, ref pErrCode, ref pMsg).ToList();
                }

                WriteApiLog(99, "v1/SetVerifyAllPass", pData, "", "I", "SC", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SC_SetVerifyAllPass", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public List<SC_SetGrpAdviceAndReqResult> SC_SetGrpAdviceAndReq(SC_SetGrpAdviceAndReqRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SC_SetGrpAdviceAndReqResult> _rtnList = new List<SC_SetGrpAdviceAndReqResult>();
            try {
                using (CRMApiSCDataContext _dc = new CRMApiSCDataContext(CRMConnectionString)) {
                    XElement _pXML_AdviceAndReq = null;
                    string _XMLStr_AdviceAndReq = Transform.ToXML(pRt.Advice_Req_Data).InnerXml;
                    _pXML_AdviceAndReq = XElement.Parse(_XMLStr_AdviceAndReq);

                    XElement _pXML_TaskSheet = null;
                    string _XMLStr_TaskSheet = Transform.ToXML(pRt.TaskSheet_Data).InnerXml;
                    _pXML_TaskSheet = XElement.Parse(_XMLStr_TaskSheet);

                    _rtnList = _dc.SC_SetGrpAdviceAndReq(pRt.wUpdBy, _pXML_AdviceAndReq, _pXML_TaskSheet, ref pErrCode, ref pMsg).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SC_SetGrpAdviceAndReq", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public List<SC_SetComplaintAndFollowResult> SC_SetComplaintAndFollow(SC_SetComplaintAndFollowRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SC_SetComplaintAndFollowResult> _rtnList = new List<SC_SetComplaintAndFollowResult>();
            try {
                using (CRMApiSCDataContext _dc = new CRMApiSCDataContext(CRMConnectionString)) {
                    XElement _pXML_Complaint = null;
                    string _XMLStr_Complaint = Transform.ToXML(pRt.Complaint_Data).InnerXml;
                    _pXML_Complaint = XElement.Parse(_XMLStr_Complaint);

                    XElement _pXML_Follow = null;
                    string _XMLStr_Follow = Transform.ToXML(pRt.Follow_Data).InnerXml;
                    _pXML_Follow = XElement.Parse(_XMLStr_Follow);

                    _rtnList = _dc.SC_SetComplaintAndFollow(_pXML_Complaint, _pXML_Follow, ref pErrCode, ref pMsg).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SC_SetComplaintAndFollow", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public List<SetApiAuthDoneResult> SetApiAuthDone(long pRequestID, string pGuid, char pIsSuccess, string pQueryStr, ref int? pErrCode, ref string pMsg) {
            List<SetApiAuthDoneResult> _rtnList = new List<SetApiAuthDoneResult>();
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString)) {
                    _rtnList = _dc.SetApiAuthDone(pRequestID, pGuid, pIsSuccess, pQueryStr, ref pErrCode, ref pMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetApiAuthDone", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }


        //// 1.1 直接授信信用額
        //public List<SC_GetCreditLimitInfoResult> SC_GetCreditLimitInfo(SC_GetCreditLimitRt pRt, ref string pMsg) {
        //    List<SC_GetCreditLimitInfoResult> _rtn = new List<SC_GetCreditLimitInfoResult>();
        //    try {
        //        using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString_api)) {
        //            _rtn = _dc.SC_GetCreditLimitInfo(pRt.group_type).ToList();
        //            pMsg = "OK";
        //        }
        //    } catch (Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SC_GetCreditLimitInfo", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //    return _rtn;
        //}

        // 99.1 Sun Transfer Centre
        public List<SUN_SetTransferCentreResult> SUN_SetTransferCentre(SUN_SetTransferCentreRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SUN_SetTransferCentreResult> _rtn = new List<SUN_SetTransferCentreResult>();
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString)) {

                    XElement _pXML_fm = null;
                    string _XMLStr_fm = Transform.ToXML<SUNAppTransferModel>(pRt.pTransferModel_FM).InnerXml;
                    _pXML_fm = XElement.Parse(_XMLStr_fm);


                    XElement _pXML_to = null;
                    string _XMLStr_to = Transform.ToXML<SUNAppTransferModel>(pRt.pTransferModel_TO).InnerXml;
                    _pXML_to = XElement.Parse(_XMLStr_to);
                                       

                    _rtn = _dc.SUN_SetTransferCentre(pRt.pLicense_Key, _pXML_fm, _pXML_to, pRt.pRequestID, ref pErrCode, ref pMsg).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_SetTransferCentre", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<SUN_SetTransferCentreV2Result> SUN_SetTransferCentreV2(SUN_SetTransferCentreRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SUN_SetTransferCentreV2Result> _rtn = new List<SUN_SetTransferCentreV2Result>();
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString)) {

                    XElement _pXML_fm = null;
                    string _XMLStr_fm = Transform.ToXML<SUNAppTransferModel>(pRt.pTransferModel_FM).InnerXml;
                    _pXML_fm = XElement.Parse(_XMLStr_fm);


                    XElement _pXML_to = null;
                    string _XMLStr_to = Transform.ToXML<SUNAppTransferModel>(pRt.pTransferModel_TO).InnerXml;
                    _pXML_to = XElement.Parse(_XMLStr_to);

                    XElement _pXML_preview = null;
                    string _XMLStr_preview = Transform.ToXML<SUN_SetTransferCentre_Preview>(pRt.pTransferModel_Preview).InnerXml;
                    _pXML_to = XElement.Parse(_XMLStr_to);


                    _rtn = _dc.SUN_SetTransferCentreV2(pRt.pLicense_Key, _pXML_fm, _pXML_to, _pXML_preview, pRt.pRequestID, ref pErrCode, ref pMsg).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_SetTransferCentreV2", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        //// 99.2 Sun Set IVR
        public List<SUN_SetIVRResult> SUN_SetIVR(string pData, string license_key, XElement pXML, long pRequestID, ref int? pErrCode, ref string pMsg) {
            List<SUN_SetIVRResult> _rtnList = new List<SUN_SetIVRResult>();
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString)) {
                    _rtnList = _dc.SUN_SetIVR(license_key, pXML, pRequestID, ref pErrCode, ref pMsg).ToList();
                }

                WriteApiLog(99, "v1/SUN_SetIVR", pData, pXML.ToString() + " RequestID=" + pRequestID.ToString(), "I", "SUN", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_SetIVR", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }


        // 99.3 TG Set Exp Transfer
        public List<TG_SetExpTransferResult> TG_SetExpTransfer(string pData, string license_key, XElement pXML, long pRequestID, ref int? pErrCode, ref string pMsg) {
            List<TG_SetExpTransferResult> _rtnList = new List<TG_SetExpTransferResult>();
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString)) {
                    _rtnList = _dc.TG_SetExpTransfer(license_key, pXML, pRequestID, ref pErrCode, ref pMsg).ToList();
                }

                WriteApiLog(99, "v1/SetExpTransferBy", pData, pXML.ToString() + " RequestID=" + pRequestID.ToString(), "I", "TG", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("TG_SetExpTransferBy", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public SC_GetTelRequestResult SC_GetTelRequest(string pGuid, ref int? pErrCode, ref string pMsg) {
            SC_GetTelRequestResult _tr = new SC_GetTelRequestResult();
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString)) {
                    if (_tr == null) {
                        pMsg = "Invalid GUID";
                        pErrCode = 50001;

                    } else {
                        _tr = _dc.SC_GetTelRequest(pGuid).FirstOrDefault();
                    }
                }
            } catch (Exception _ex) {
                pErrCode = 999;
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("TG_SetExpTransferBy", _ex);
                throw new Exception(_ex.Message);
            }

            return _tr;
        }


        public UpdateStatusResultModel SC_SetAppIVRStatus(string pActionName, string pStatus, string pStatusMessage, string pGuid, string pIVRVerify, string pIVRNew, string pPartialDigitStr, string pOriData, long pRequestID, string pLicenseKey, ref int pRtnCode, ref string pRtnMessage) {
            // (_actionName == "IVR_PARTIAL" || _actionName == "IVR_CHANGE" || _actionName == "IVR_RESET"))
            UpdateStatusResultModel _rslt = new UpdateStatusResultModel();
            UpdateStatusModel _model = new UpdateStatusModel() {
                guid = pGuid,
                type = "CISCO"
            };

            _rslt.result = "0";

            XElement _XML = null;
            string _XMLStr = "";
            int? _code = -1;
            string _msg = "";

            SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
            _symCrpt.Salt = DbLang.wSalt;

            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString)) {
                    _dc.CommandTimeout = 15;

                    SC_GetTelRequestResult _tr = _dc.SC_GetTelRequest(pGuid).FirstOrDefault();

                    if (_tr == null) {
                        _rslt.msg = "Invalid GUID";
                        _rslt.code = "50001";

                        return _rslt;
                    }

                    _model.tel_ext = _tr.wTelExt_In;
                    _model.datetime = DateTime.Now;

                    if (pActionName == "IVR_PARTIAL") { //0000      
                        if (pStatus == "0") {
                            GetAgent_ByKeyResult _a = _dc.GetAgent_ByKey(_tr.wAgentCodeIn).FirstOrDefault();
                            _model.pwd = pIVRVerify;

                            if (_a != null) {

                                string _agentIVR = _symCrpt.Decrypt(_a.wIVRPwd);
                                if (string.IsNullOrEmpty(pPartialDigitStr)) {
                                    if (_agentIVR == _symCrpt.Decrypt(pIVRVerify)) {
                                        _model.status = "0007";
                                        _rslt.result = "7";
                                        _rslt.code = "0";
                                        _rslt.msg = "";

                                        pRtnCode = 0;
                                        pRtnMessage = "IVR Verify Success";
                                    } else {
                                        _model.status = "0006";
                                        _rslt.result = "6";
                                        _rslt.code = "50001";
                                        _rslt.msg = "Invalid PIN";

                                        SetPushData(_model, _tr, _dc);

                                        pRtnCode = 20001001;
                                        pRtnMessage = "IVR Verify Failed";
                                        //SetApiAuthDone(pRequestID, "", 'N', pOriData, ref _code, ref _msg);
                                        return _rslt;
                                    }
                                } else {
                                    bool _partial_pass = true;
                                    int _partial_index = 0;
                                    string _decryptedPwd = _symCrpt.Decrypt(pIVRVerify);

                                    string[] _digitArr = pPartialDigitStr.Split('-');

                                    if (_digitArr.Count() > 0) {
                                        foreach (string item in pPartialDigitStr.Split('-')) {
                                            if (_decryptedPwd.Substring(_partial_index, 1) != _agentIVR.Substring(int.Parse(item) - 1, 1)) {
                                                _partial_pass = false;
                                            }
                                            _partial_index = _partial_index + 1;
                                        }
                                    } else {
                                        _partial_pass = false;
                                    }

                                    if (!_partial_pass) {
                                        _model.status = "0006";
                                        _rslt.result = "6";
                                        _rslt.code = "50001";
                                        _rslt.msg = "Invalid PIN";

                                        SetPushData(_model, _tr, _dc);

                                        pRtnCode = 20001001;
                                        pRtnMessage = "IVR Verify Failed";
                                        //SetApiAuthDone(pRequestID, "", 'N', pOriData, ref _code, ref _msg);

                                        return _rslt;
                                    } else {
                                        _model.status = "0007";
                                        _rslt.result = "7";
                                        _rslt.code = "0";
                                        _rslt.msg = "";

                                        pRtnCode = 0;
                                        pRtnMessage = "IVR Verify Success";
                                    }
                                }
                            } else {
                                _model.status = "0006";
                                _rslt.result = "6";
                                _rslt.code = "50001";
                                _rslt.msg = "Invalid Agent";

                                SetPushData(_model, _tr, _dc);

                                pRtnCode = 20001001;
                                pRtnMessage = "IVR Verify Failed";
                                //SetApiAuthDone(pRequestID, "", 'N', pOriData, ref _code, ref _msg);

                                return _rslt;
                            }
                        } else {
                            _model.status = pStatus;
                            _rslt.result = "6";
                            _rslt.code = "50001";
                            _rslt.msg = pStatusMessage;

                            SetPushData(_model, _tr, _dc, pStatusMessage);

                            pRtnCode = 20001001;
                            pRtnMessage = "IVR Verify Failed";

                            return _rslt;
                        }
                    } else if (pActionName == "IVR_RESET") { //0001                        
                        if (string.IsNullOrEmpty(pIVRNew)) {
                            _model.status = "0004";
                            _rslt.result = "6";
                            _rslt.code = "50001";
                            _rslt.msg = "PIN cannot be null or empty";

                            SetPushData(_model, _tr, _dc);

                            pRtnCode = 20001002;
                            pRtnMessage = "PIN cannot be null or empty";
                            SetApiAuthDone(pRequestID, "", 'N', pOriData, ref _code, ref _msg);

                            return _rslt;
                        }

                        ENUM_PWD_FORMAT_RESULT _formatRslt = Func.Check_PWDFormat(pIVRNew);
                        if (_formatRslt != ENUM_PWD_FORMAT_RESULT.PWD_OK) {
                            _model.status = _formatRslt == ENUM_PWD_FORMAT_RESULT.PWD_TOO_LONG ? "2005" : _formatRslt == ENUM_PWD_FORMAT_RESULT.PWD_TOO_SHORT ? "2004" : "0004";
                            _rslt.result = "6";
                            _rslt.code = "50001";
                            _rslt.msg = "PIN should be 6 to 10 number";

                            SetPushData(_model, _tr, _dc);

                            pRtnCode = 20001003;
                            pRtnMessage = "PIN should be 6 to 10 number";
                            SetApiAuthDone(pRequestID, "", 'N', pOriData, ref _code, ref _msg);

                            return _rslt;
                        }

                        GetAgent_ByKeyResult _a = _dc.GetAgent_ByKey(_tr.wAgentCodeIn).FirstOrDefault();

                        if (_a != null) {
                            //_a.wIVRPwd = _symCrpt.Encrypt(pIVRNew);

                            List<SetIVRModel> _aList = new List<SetIVRModel>();
                            _aList.Add(new SetIVRModel() { wAgentCodeIn = _tr.wAgentCodeIn, wIVR_Old = pIVRVerify, wIVR_New = _symCrpt.Encrypt(pIVRNew), wIVR_Confirm = _symCrpt.Encrypt(pIVRNew) });

                            _XMLStr = Transform.ToXML<SetIVRModel>(_aList).InnerXml;
                            _XML = XElement.Parse(_XMLStr);

                            _code = -1;
                            _msg = "";

                            _dc.SUN_SetIVR(pLicenseKey, _XML, pRequestID, ref _code, ref _msg);

                            if (_code == 0) {
                                _model.status = "0005";
                                _rslt.code = "0";
                                _rslt.msg = "";

                                pRtnCode = 0;
                                pRtnMessage = "IVR Reset Success";

                            } else {
                                _model.status = "0004";
                                _rslt.result = "6";
                                _rslt.code = "70001";
                                _rslt.msg = "Cannot save PIN";

                                SetPushData(_model, _tr, _dc);

                                pRtnCode = 20001004;
                                pRtnMessage = "Cannot save PIN";
                                SetApiAuthDone(pRequestID, "", 'N', pOriData, ref _code, ref _msg);

                                return _rslt;
                            }
                        } else {
                            _model.status = "0004";
                            _rslt.result = "6";
                            _rslt.code = "50001";
                            _rslt.msg = "Invalid Agent";

                            SetPushData(_model, _tr, _dc);

                            pRtnCode = 20001005;
                            pRtnMessage = "IVR Reset Failed -- invalid agent";
                            SetApiAuthDone(pRequestID, "", 'N', pOriData, ref _code, ref _msg);

                            return _rslt;
                        }
                    } else if (pActionName == "IVR_CHANGE") { //0009                       
                        if (string.IsNullOrEmpty(pIVRNew)) {
                            _model.status = "0014";
                            _rslt.result = "6";
                            _rslt.code = "50001";
                            _rslt.msg = "PIN cannot be null or empty";

                            SetPushData(_model, _tr, _dc);

                            pRtnCode = 20001002;
                            pRtnMessage = "IVR Change Failed -- Pwd cannot be empty";
                            SetApiAuthDone(pRequestID, "", 'N', pOriData, ref _code, ref _msg);

                            return _rslt;
                        }

                        ENUM_PWD_FORMAT_RESULT _formatRslt = Func.Check_PWDFormat(pIVRNew);
                        if (_formatRslt != ENUM_PWD_FORMAT_RESULT.PWD_OK) {
                            _model.status = _formatRslt == ENUM_PWD_FORMAT_RESULT.PWD_TOO_LONG ? "2005" : _formatRslt == ENUM_PWD_FORMAT_RESULT.PWD_TOO_SHORT ? "2004" : "0014";
                            _rslt.result = "6";
                            _rslt.code = "50001";
                            _rslt.msg = "PIN should be 6 to 10 number";

                            SetPushData(_model, _tr, _dc);

                            pRtnCode = 20001003;
                            pRtnMessage = "IVR Change Failed -- PIN should be 6 to 10 number";
                            SetApiAuthDone(pRequestID, "", 'N', pOriData, ref _code, ref _msg);

                            return _rslt;
                        }

                        GetAgent_ByKeyResult _a = _dc.GetAgent_ByKey(_tr.wAgentCodeIn).FirstOrDefault();

                        if (_a != null) {
                            //_a.wIVRPwd = _symCrpt.Encrypt(pIVRNew);

                            List<SetIVRModel> _aList = new List<SetIVRModel>();
                            _aList.Add(new SetIVRModel() { wAgentCodeIn = _tr.wAgentCodeIn, wIVR_Old = pIVRVerify, wIVR_New = _symCrpt.Encrypt(pIVRNew), wIVR_Confirm = _symCrpt.Encrypt(pIVRNew) });

                            _XMLStr = Transform.ToXML<SetIVRModel>(_aList).InnerXml;
                            _XML = XElement.Parse(_XMLStr);

                            _code = -1;
                            _msg = "";

                            _dc.SUN_SetIVR(pLicenseKey, _XML, pRequestID, ref _code, ref _msg);

                            if (_code == 0) {
                                _model.status = "0015";
                                _rslt.code = "0";
                                _rslt.msg = "";

                                pRtnCode = 0;
                                pRtnMessage = "IVR Update Success";
                            } else {
                                _model.status = "0014";
                                _rslt.result = "6";
                                _rslt.code = "70001";
                                _rslt.msg = "Cannot save PIN";

                                SetPushData(_model, _tr, _dc);

                                pRtnCode = 20001004;
                                pRtnMessage = "IVR Change Failed -- Cannot save PIN";
                                SetApiAuthDone(pRequestID, "", 'N', pOriData, ref _code, ref _msg);

                                return _rslt;
                            }
                        } else {
                            _model.status = "0014";
                            _rslt.result = "6";
                            _rslt.code = "50001";
                            _rslt.msg = "Invalid Agent";

                            SetPushData(_model, _tr, _dc);

                            pRtnCode = 20001005;
                            pRtnMessage = "IVR Change Failed -- Invalid Agent";
                            SetApiAuthDone(pRequestID, "", 'N', pOriData, ref _code, ref _msg);

                            return _rslt;
                        }
                    }

                    //Set ePushData
                    SetPushData(_model, _tr, _dc);

                    SetApiAuthDone(pRequestID, "", 'Y', pOriData, ref _code, ref _msg);

                    _rslt.code = (_code ?? 0).ToString();
                    _rslt.msg = _msg ?? "";
                }
            } catch (Exception _ex) {
                _rslt.result = "0";
                _rslt.code = _ex.Data.Contains("HelpLink.EvtID") ? _ex.Data["HelpLink.EvtID"].ToString() : "70001";
                _rslt.msg = _ex.Message;
            }

            return _rslt;
        }


        public List<SC_SetResetOTPResult> SC_SetResetOTP(string license_key, string pType, long pRequestID, ref int? pErrCode, ref string pMsg) {
            List<SC_SetResetOTPResult> _rtnList = new List<SC_SetResetOTPResult>();
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString)) {
                    _rtnList = _dc.SC_SetResetOTP(license_key, pType, pRequestID, "", ref pErrCode, ref pMsg).ToList();
                }

                WriteApiLog(99, "v1/SetResetOTP", pRequestID.ToString(), "", "I", "SC", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SC_SetResetOTP", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }

        public SC_GetRequestIDRemainTimeResult SC_GetRequestIDRemainTime(Models.RequestModel.SC_GetRequestIDRemainTimeRt pRt, ref int? pCode, ref string pMsg) {
            SC_GetRequestIDRemainTimeResult _rtn = new SC_GetRequestIDRemainTimeResult();
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString_api)) {
                    _rtn = _dc.SC_GetRequestIDRemainTime(pRt.RequestId, ref pCode, ref pMsg).FirstOrDefault();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SC_GetRequestIDRemainTime", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<SC_GetServiceCounterResult> SC_GetServiceCounter(SC_GetServiceCounterRt pRt, ref int? pCode, ref string pMsg) {
            List<SC_GetServiceCounterResult> _rtn = new List<SC_GetServiceCounterResult>();
            try {
                using (CRMApiSCDataContext _dc = new CRMApiSCDataContext(CRMConnectionString)) {
                    _rtn = _dc.SC_GetServiceCounter(pRt.wName, ref pCode, ref pMsg).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SC_GetServiceCounter", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<SC_GetDepartmentResult> SC_GetDepartment(SC_GetDepartmentRt pRt, ref int? pCode, ref string pMsg) {
            List<SC_GetDepartmentResult> _rtn = new List<SC_GetDepartmentResult>();
            try {
                using (CRMApiSCDataContext _dc = new CRMApiSCDataContext(CRMConnectionString)) {
                    _rtn = _dc.SC_GetDepartment(pRt.wCode, pRt.wLangCd ?? "zh-tw", ref pCode, ref pMsg).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SC_GetDepartment", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<SC_GetUserListResult> SC_GetUserList(SC_GetUserListRt pRt, ref int? pCode, ref string pMsg) {
            List<SC_GetUserListResult> _rtn = new List<SC_GetUserListResult>();
            try {
                using (CRMApiSCDataContext _dc = new CRMApiSCDataContext(CRMConnectionString)) {
                    _rtn = _dc.SC_GetUserList(pRt.wADAccount, pRt.wLangCd ?? "zh-tw", ref pCode, ref pMsg).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SC_GetUserList", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<SC_GetLookUpByTypeListResult> SC_GetLookUpByTypeList(SC_GetLookUpByTypeListRt pRt, ref int? pCode, ref string pMsg) {
            List<SC_GetLookUpByTypeListResult> _rtn = new List<SC_GetLookUpByTypeListResult>();
            try {
                using (CRMApiSCDataContext _dc = new CRMApiSCDataContext(CRMConnectionString)) {
                    XElement _pXML = null;
                    string _XMLStr = Transform.ToXML(pRt.Type_Data).InnerXml;
                    _pXML = XElement.Parse(_XMLStr);

                    _rtn = _dc.SC_GetLookUpByTypeList(_pXML, pRt.wLangCd ?? "zh-tw", ref pCode, ref pMsg).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SC_GetLookUpByTypeList", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<SC_GetTaskSheetTypeListResult> SC_GetTaskSheetTypeList(SC_GetTaskSheetTypeRt pRt, ref int? pCode, ref string pMsg) {
            List<SC_GetTaskSheetTypeListResult> _rtn = new List<SC_GetTaskSheetTypeListResult>();
            try {
                using (CRMApiSCDataContext _dc = new CRMApiSCDataContext(CRMConnectionString)) {
                    _rtn = _dc.SC_GetTaskSheetTypeList(pRt.wDepartmentCode, pRt.wLangCd ?? "zh-tw", ref pCode, ref pMsg).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SC_GetTaskSheetTypeList", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<SC_GetCompanyListResult> SC_GetCompanyList(SC_GetCompanyListRt pRt, ref int? pCode, ref string pMsg) {
            List<SC_GetCompanyListResult> _rtn = new List<SC_GetCompanyListResult>();
            try {
                using (CRMApiSCDataContext _dc = new CRMApiSCDataContext(CRMConnectionString)) {
                    _rtn = _dc.SC_GetCompanyList(pRt.wLangCd ?? "zh-tw", ref pCode, ref pMsg).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SC_GetCompanyList", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<SC_GetAdviceAndReqResult> SC_GetAdviceAndReq(SC_GetAdviceAndReqRt pRt, ref int? pCode, ref string pMsg) {
            List<SC_GetAdviceAndReqResult> _rtn = new List<SC_GetAdviceAndReqResult>();
            try {
                using (CRMApiSCDataContext _dc = new CRMApiSCDataContext(CRMConnectionString)) {
                    _rtn = _dc.SC_GetAdviceAndReq(pRt.RowID, ref pCode, ref pMsg).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SC_GetAdviceAndReq", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<SC_GetTaskSheetByRelatedRidResult> SC_GetTaskSheetByRelatedRid(SC_GetTaskSheetByRelatedRidRt pRt, ref int? pCode, ref string pMsg) {
            List<SC_GetTaskSheetByRelatedRidResult> _rtn = new List<SC_GetTaskSheetByRelatedRidResult>();
            try {
                using (CRMApiSCDataContext _dc = new CRMApiSCDataContext(CRMConnectionString)) {
                    _rtn = _dc.SC_GetTaskSheetByRelatedRid(pRt.pRelatedType, pRt.pRelatedRid, ref pCode, ref pMsg).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SC_GetTaskSheetByRelatedRid", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<SC_GetComplaintResult> SC_GetComplaint(SC_GetComplaintRt pRt, ref int? pCode, ref string pMsg) {
            List<SC_GetComplaintResult> _rtn = new List<SC_GetComplaintResult>();
            try {
                using (CRMApiSCDataContext _dc = new CRMApiSCDataContext(CRMConnectionString)) {
                    _rtn = _dc.SC_GetComplaint(pRt.RowID, ref pCode, ref pMsg).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SC_GetComplaint", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<SC_GetComplaintFollowByComplaintRidResult> SC_GetComplaintFollowByComplaintRid(SC_GetComplaintFollowByComplaintRidRt pRt, ref int? pCode, ref string pMsg) {
            List<SC_GetComplaintFollowByComplaintRidResult> _rtn = new List<SC_GetComplaintFollowByComplaintRidResult>();
            try {
                using (CRMApiSCDataContext _dc = new CRMApiSCDataContext(CRMConnectionString)) {
                    _rtn = _dc.SC_GetComplaintFollowByComplaintRid(pRt.pComplaintRid, ref pCode, ref pMsg).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SC_GetComplaintFollowByComplaintRid", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }


        public List<GetCompPerformanceInfoResult> GetCompPerformanceInfo(string pYearMth) {
            List<GetCompPerformanceInfoResult> _rtnLst = new List<GetCompPerformanceInfoResult>();
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString_api)) {
                    _rtnLst = _dc.GetCompPerformanceInfo(pYearMth).ToList();
                }
                return _rtnLst;
            } catch (Exception ex) {
                AcsUtils.WriteEvtLog("GetCompPerformanceInfo", ex);
                throw new Exception(ex.Message);
            }
        }

        public List<GetCompPerformanceInfoOverviewResult> GetCompPerformanceInfoOverview(string pYearMth) {
            List<GetCompPerformanceInfoOverviewResult> _rtnLst = new List<GetCompPerformanceInfoOverviewResult>();
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString_api)) {
                    _rtnLst = _dc.GetCompPerformanceInfoOverview(pYearMth).ToList();
                }
                return _rtnLst;
            } catch (Exception ex) {
                AcsUtils.WriteEvtLog("GetCompPerformanceInfoOverview", ex);
                throw new Exception(ex.Message);
            }
        }


        public SC_SetResetAgentLockResult SC_SetResetAgentLock(string pAgentCodeIn, string pAgentCodeIn_Auth, ref int? pErrCode, ref string pMsg) {
            SC_SetResetAgentLockResult _tr = new SC_SetResetAgentLockResult();
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString)) {

                    _tr = _dc.SC_SetResetAgentLock(pAgentCodeIn, pAgentCodeIn_Auth, ref pErrCode, ref pMsg).FirstOrDefault();


                }
            } catch (Exception _ex) {
                pErrCode = 999;
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SC_SetResetAgentLock", _ex);
                throw new Exception(_ex.Message);
            }

            return _tr;
        }

        public void SetQRCodeToken(string pAgentCodeIn, string pGuid, long pRequestId, ref int? pErrCode, ref string pMsg) {
            List<GetAgentByCodeInResult> _rtn = new List<GetAgentByCodeInResult>();
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString)) {
                    _dc.SetQRCodeToken(pAgentCodeIn, null, pGuid, pRequestId, 'U', ref pErrCode, ref pMsg);
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SetQRCodeToken", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public SC_GetQRCodeRequestResult SC_GetQRCodeRequest(string pGuid, char pCheckStatus) {
            List<SC_GetQRCodeRequestResult> _rtnList = new List<SC_GetQRCodeRequestResult>();

            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString_api)) {
                    _rtnList = _dc.SC_GetQRCodeRequest(pGuid, pCheckStatus).ToList();

                    if (_rtnList.Count() > 0) {
                        return _rtnList.FirstOrDefault();
                    } else {
                        return null;
                    }

                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SC_GetQRCodeRequest", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetAgentAuthAccess(string pXMLString, ref int? pErrCode, ref string pMsg) {
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString)) {
                    _dc.CommandTimeout = 45;
                    _dc.SetAgentAuthAccess(XElement.Parse(pXMLString), 95, 0, "", ref pErrCode, ref pMsg);
                }

                WriteApiLog(99, "v1/SetAgentAuthAccess", "", pXMLString, "I", "SC", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentAuthAccess", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //2019-06-17 個人化 (OP#30231, 股東下線管理 API)

        /// <summary>
        /// SC1.1.7 SetAgentProfileOverdueMarkerSet 下線過期出碼通知
        /// </summary>
        public void SetAgentProfileOverdueMarkerSet(string pBaseJson, string pJson, ref int? pErrCode, ref string pMsg) {
            try {
                using (SUNERPApiSCDataContext _dc = new SUNERPApiSCDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = 45;
                    _dc.SUN_SetAgentProfileOverdueMarkerSet(pBaseJson, pJson, 'N', ref pErrCode, ref pMsg);
                }

                WriteApiLog(99, "v1/SetAgentProfileOverdueMarkerSet", "", pJson, "I", "SC", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentProfileOverdueMarkerSet", _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// SC1.1.8 SetAgentProfileConditionSet 下線戶口條件設定
        /// </summary>
        public void SetAgentProfileConditionSet(string pBaseJson, string pJson, ref int? pErrCode, ref string pMsg) {
            try {
                using (SUNERPApiSCDataContext _dc = new SUNERPApiSCDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = 45;
                    _dc.SUN_SetAgentProfileConditionSet(pBaseJson, pJson, 'N', ref pErrCode, ref pMsg);
                }

                WriteApiLog(99, "v1/SetAgentProfileConditionSet", "", pJson, "I", "SC", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentProfileConditionSet", _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// SC1.1.9  SetAgentProfileCommSet 佣金設定
        /// </summary>
        public void SetAgentProfileCommSet(string pBaseJson, string pJson, ref int? pErrCode, ref string pMsg) {
            try {
                using (SUNERPApiSCDataContext _dc = new SUNERPApiSCDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = 45;
                    _dc.SUN_SetAgentProfileCommSet(pBaseJson, pJson, 1, 'N', ref pErrCode, ref pMsg);
                }
                WriteApiLog(99, "v1/SetAgentProfileCommSet", "", pJson, "I", "SC", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentProfileCommSet", _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// SC1.1.10  SetAgentProfileCommSetLocation 佣金設定-地区 Set
        /// </summary>
        public void SetAgentProfileCommSetLocation(string pBaseJson, string pJson, ref int? pErrCode, ref string pMsg) {
            try {
                using (SUNERPApiSCDataContext _dc = new SUNERPApiSCDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = 45;
                    _dc.SUN_SetAgentProfileCommSet(pBaseJson, pJson, 2, 'N', ref pErrCode, ref pMsg);
                }

                WriteApiLog(99, "v1/SetAgentProfileCommSetLocation", "", pJson, "I", "SC", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentProfileCommSetLocation", _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// SC1.1.11 SetAgentProfileCommSetComp 佣金設定-公司 Set
        /// </summary>
        public void SetAgentProfileCommSetComp(string pBaseJson, string pJson, ref int? pErrCode, ref string pMsg) {
            try {
                using (SUNERPApiSCDataContext _dc = new SUNERPApiSCDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = 45;
                    _dc.SUN_SetAgentProfileCommSet(pBaseJson, pJson, 3, 'N', ref pErrCode, ref pMsg);
                }

                WriteApiLog(99, "v1/SetAgentProfileCommSetComp", "", pJson, "I", "SC", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentProfileCommSetComp", _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// SC1.1.12  SetAgentProfileCommSetCurrCode  佣金設定-貨幣 Set
        /// </summary>
        public void SetAgentProfileCommSetCurrCode(string pBaseJson, string pJson, ref int? pErrCode, ref string pMsg) {
            try {
                using (SUNERPApiSCDataContext _dc = new SUNERPApiSCDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = 45;
                    _dc.SUN_SetAgentProfileCommSet(pBaseJson, pJson, 4, 'N', ref pErrCode, ref pMsg);
                }

                WriteApiLog(99, "v1/SetAgentProfileCommSetCurrCode", "", pJson, "I", "SC", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentProfileCommSetCurrCode", _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// SC1.1.13  SetAgentProfileBPlayRatio B仔佔成
        /// </summary>
        public void SetAgentProfileBPlayRatio(string pBaseJson, string pJson, ref int? pErrCode, ref string pMsg) {
            try {
                using (SUNERPApiSCDataContext _dc = new SUNERPApiSCDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = 45;
                    _dc.SUN_SetAgentProfileBPlayRatio(pBaseJson, pJson, ref pErrCode, ref pMsg);
                }

                WriteApiLog(99, "v1/SetAgentProfileBPlayRatio", "", pJson, "I", "SC", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentProfileBPlayRatio", _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// SC1.1.14 SetAgentProfileBPlayRatioComp B仔佔成-地區
        /// </summary>
        public void SetAgentProfileBPlayRatioComp(string pBaseJson, string pJson, ref int? pErrCode, ref string pMsg) {
            try {
                using (SUNERPApiSCDataContext _dc = new SUNERPApiSCDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = 45;
                    _dc.SUN_SetAgentProfileBPlayRatioComp(pBaseJson, pJson, 'N', ref pErrCode, ref pMsg);
                }

                WriteApiLog(99, "v1/SetAgentProfileBPlayRatioComp", "", pJson, "I", "SC", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentProfileBPlayRatioComp", _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// SC1.1.15 SetAgentProfileSelfConditionSet 下線獨立戶口設置 （本戶口設定）
        /// </summary>
        public void SetAgentProfileSelfConditionSet(string pBaseJson, string pJson, ref int? pErrCode, ref string pMsg) {
            try {
                using (SUNERPApiSCDataContext _dc = new SUNERPApiSCDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = 45;
                    _dc.SUN_SetAgentProfileSelfConditionSet(pBaseJson, pJson, 'N', ref pErrCode, ref pMsg);
                }

                WriteApiLog(99, "v1/SetAgentProfileSelfConditionSet", "", pJson, "I", "SC", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentProfileSelfConditionSet", _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// SC1.1.16 SetAgentProfileDownConditionSet 下線獨立戶口設置 （下線戶口設定)
        /// </summary>
        public void SetAgentProfileDownConditionSet(string pBaseJson, string pJson, ref int? pErrCode, ref string pMsg) {
            try {
                using (SUNERPApiSCDataContext _dc = new SUNERPApiSCDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = 45;
                    _dc.SUN_SetAgentProfileDownConditionSet(pBaseJson, pJson, 'N', ref pErrCode, ref pMsg);
                }

                WriteApiLog(99, "v1/SetAgentProfileDownConditionSet", "", pJson, "I", "SC", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentProfileDownConditionSet", _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// SC1.1.17 SetAgentProfileHoldChipTran 凍結下線存款
        /// </summary>
        public void SetAgentProfileHoldChipTran(string pBaseJson, string pJson, ref int? pErrCode, ref string pMsg) {
            try {
                using (SUNERPApiSCDataContext _dc = new SUNERPApiSCDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = 45;
                    _dc.SUN_SetAgentProfileHoldChipTran(pBaseJson, pJson, 'N', ref pErrCode, ref pMsg);
                }

                WriteApiLog(99, "v1/SetAgentProfileHoldChipTran", "", pJson, "I", "SC", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentProfileHoldChipTran", _ex);
                throw new Exception(_ex.Message);
            }
        }


        /// <summary>
        /// SC1.1.18 SetAgentProfileCancelHoldChipTran 凍結下線存款 (取消)
        /// </summary>
        public void SetAgentProfileCancelHoldChipTran(string pBaseJson, string pJson, ref int? pErrCode, ref string pMsg) {
            try {
                using (SUNERPApiSCDataContext _dc = new SUNERPApiSCDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = 45;
                    _dc.SUN_SetAgentProfileCancelHoldChipTran(pBaseJson, pJson, 'N', ref pErrCode, ref pMsg);
                }

                WriteApiLog(99, "v1/SetAgentProfileCancelHoldChipTran", "", pJson, "I", "SC", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentProfileCancelHoldChipTran", _ex);
                throw new Exception(_ex.Message);
            }
        }
        /// <summary>
        /// SC1.1.19 SetAgentProfileSetEnableAppsSetting 股東是否可在APP進行修改
        /// </summary>
        public void SetAgentProfileSetEnableAppsSetting(string pBaseJson, string pJson, ref int? pErrCode, ref string pMsg) {
            try {
                using (SUNERPApiSCDataContext _dc = new SUNERPApiSCDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = 45;
                    _dc.SUN_SetAgentProfileSetEnableAppsSetting(pBaseJson, pJson, 'N', ref pErrCode, ref pMsg);
                }

                WriteApiLog(99, "v1/SetAgentProfileSetEnableAppsSetting", "", pJson, "I", "SC", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentProfileSetEnableAppsSetting", _ex);
                throw new Exception(_ex.Message);
            }
        }

        /// <summary>
        /// SC1.1.20 SetAgentProfileCreditSet 下線獨立戶口設置 （批額設定）
        /// </summary>
        public void SetAgentProfileCreditSet(string pBaseJson, string pJson, ref int? pErrCode, ref string pMsg) {
            try {
                using (SUNERPApiSCDataContext _dc = new SUNERPApiSCDataContext(SUNERPConnectionString)) {
                    _dc.CommandTimeout = 45;
                    _dc.SUN_SetAgentProfileCreditSet(pBaseJson, pJson, 'N', ref pErrCode, ref pMsg);
                }

                WriteApiLog(99, "v1/SetAgentProfileCreditSet", "", pJson, "I", "SC", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentProfileCreditSet", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetLookUpResult> GetLookUp() {
            List<GetLookUpResult> _rtn = new List<GetLookUpResult>();
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString_api)) {
                    _rtn = _dc.GetLookUp().ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetLookUp", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetCountryCodeResult> GetCountryCode() {
            List<GetCountryCodeResult> _rtn = new List<GetCountryCodeResult>();
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString_api)) {
                    _rtn = _dc.GetCountryCode().ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetCountryCode", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetAgent_ByKeyResult> GetAgent_ByKey(string pAgentCodeIn) {
            List<GetAgent_ByKeyResult> _rtn = new List<GetAgent_ByKeyResult>();
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString_api)) {
                    _rtn = _dc.GetAgent_ByKey(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgent_ByKey", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public string SetAgentInsert(string pXMLString, string pXML_UsrSMSTel, string pXML_UsrSMSGroupSet, ref int? pErrCode, ref string pMsg) {
            string _agentCodeIn = "";
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString)) {
                    _dc.CommandTimeout = 45;
                    var obj = _dc.SetAgentInsert("", ref pErrCode, ref pMsg, 95, XElement.Parse(pXMLString), true, XElement.Parse(pXML_UsrSMSTel), XElement.Parse(pXML_UsrSMSGroupSet)).FirstOrDefault();
                    _agentCodeIn = obj.wAgentCodeIn;
                }

                WriteApiLog(99, "v1/SetAgentInsert", "", pXMLString, "I", "SC", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentInsert", _ex);
                throw new Exception(_ex.Message);
            }
            return _agentCodeIn;
        }

        public void SetDocumentWithThumbnail(string pXMLPhotoStr, byte[] pByteFile, ref int? pErrCode, ref string pMsg) {
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString)) {
                    _dc.CommandTimeout = 45;
                    _dc.SetDocumentWithThumbnail(XElement.Parse(pXMLPhotoStr), 'I', 95, pByteFile, Utils.ResampleJPG(pByteFile, 750), Utils.ResampleJPG(pByteFile, 75), 'N', "", ref pErrCode, ref pMsg);
                }

                WriteApiLog(99, "v1/SetDocumentWithThumbnail", "", pXMLPhotoStr, "I", "SC", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetDocumentWithThumbnail", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetDocument(string pXMLPhotoStr, byte[] pByteFile, ref int? pErrCode, ref string pMsg) {
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString)) {
                    _dc.CommandTimeout = 45;
                    _dc.SetDocument(XElement.Parse(pXMLPhotoStr), 'I', 95, new System.Data.Linq.Binary(pByteFile), 'N', "", ref pErrCode, ref pMsg);
                }

                WriteApiLog(99, "v1/SetDocument", "", pXMLPhotoStr, "I", "SC", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetDocument", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCompany_ByCompNoResult> GetCompany_ByCompNo(int pCompNo, ref string pMsg) {
            List<GetCompany_ByCompNoResult> _rtnList = null;
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString_api)) {
                    _rtnList = _dc.GetCompany_ByCompNo(pCompNo).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCompany_ByCompNo", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<SetApiAuthLogResult> SetApiAuthLog(long pRequestID, string pProcessID, string pQueryStr, ref int? pErrCode, ref string pMsg) {
            List<SetApiAuthLogResult> _rtnList = new List<SetApiAuthLogResult>();
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString)) {
                    _rtnList = _dc.SetApiAuthLog(pRequestID, pProcessID, pQueryStr, ref pErrCode, ref pMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetApiAuthLog", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }


        public void SetPostrUrlLog(string pApiName, string pQueryStr, string pPostData, string pResponse, long pReferRID) {
            try {
                WriteApiLog(99, pApiName, pQueryStr, pPostData, "I", "SC", pResponse, pReferRID, "C");

                //For Retry
                if (pApiName == "NotifyUrl" && pResponse.Contains("[Err]")) {
                    WriteApiLog(99, pApiName, pQueryStr, pPostData, "O", "SC", pResponse, pReferRID, "O");
                }

            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SC Write ApiLog Error " + pApiName, _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetApiLogQueue_ReferRIDResult> GetApiLogQueue_ReferRID(string pApiName, long pReferRID) {
            List<GetApiLogQueue_ReferRIDResult> _rtn = new List<GetApiLogQueue_ReferRIDResult>();
            try {
                using (Rollsmary_SyncDataContext _dc = new Rollsmary_SyncDataContext(Rollsmary_SyncconnectionString)) {
                    _rtn = _dc.GetApiLogQueue_ReferRID(pApiName, pReferRID).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetApiLogQueue_ReferRID", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public void UpdateApiLog(GetApiLogQueue_ReferRIDResult pApiLog, string pExtLogMsg = "") {
            try {
                // __info.UpdateApiLog(_apiLog.RowID,   _apiLog.wResponse, _apiLog.wFailCnt, _apiLog.wStatus, _apiLog.wPostData);
                string _response = (pApiLog.wResponse ?? string.Empty);

                using (Rollsmary_SyncDataContext _dc = new Rollsmary_SyncDataContext(Rollsmary_SyncconnectionString)) {
                    _dc.spaUpdateApiLog(pApiLog.RowID, _response, pApiLog.wFailCnt, pApiLog.wStatus, pApiLog.wPostData);
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("UpdateApiLog", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public BTM_GetCheckExpenseResult BTM_GetCheckExpense(long pRequestID) {
            BTM_GetCheckExpenseResult _rtn = new BTM_GetCheckExpenseResult();
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString_api)) {
                    _rtn = _dc.BTM_GetCheckExpense(pRequestID).FirstOrDefault();
                }

            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("BTM_GetCheckExpense", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }

        public SetPitTranRequestApi_IVRResult SetPitTranRequestApi_IVR(SetPitTranRequestApi_IVRRt pRt, ref int? pErrCode, ref string pMsg) {
            SetPitTranRequestApi_IVRResult _rtn = new SetPitTranRequestApi_IVRResult();
            try {
                using (SUNERPApiSCDataContext _dc = new SUNERPApiSCDataContext(SUNERPConnectionString)) {
                    _rtn = _dc.SetPitTranRequestApi_IVR(
                        JsonConvert.SerializeObject(new BaseJsonModel() { TestMode = "0", NonceToken = "" })
                        , JsonConvert.SerializeObject(pRt)
                        , 'Y', ref pErrCode, ref pMsg).FirstOrDefault();
                }

            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SetPitTranRequestApi_IVR", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }

        public List<SUN_GetAllowTransferLocationResult> SUN_GetAllowTransferLocation(string pAgentCodeIn, string pCurrCode, ref string pMsg) {
            List<SUN_GetAllowTransferLocationResult> _rtnList = null;
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString_api)) {
                    _rtnList = _dc.SUN_GetAllowTransferLocation(pAgentCodeIn, pCurrCode).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAllowTransferLocation", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<SUN_GetTransferPreviewResult> SUN_GetTransferPreview(SUN_SetTransferCentreRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SUN_GetTransferPreviewResult> _rtnList = null;
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString)) {

                    XElement _pXML_fm = null;
                    string _XMLStr_fm = Transform.ToXML<SUNAppTransferModel>(pRt.pTransferModel_FM).InnerXml;
                    _pXML_fm = XElement.Parse(_XMLStr_fm);


                    XElement _pXML_to = null;
                    string _XMLStr_to = Transform.ToXML<SUNAppTransferModel>(pRt.pTransferModel_TO).InnerXml;
                    _pXML_to = XElement.Parse(_XMLStr_to);


                    _rtnList = _dc.SUN_GetTransferPreview(pRt.pLicense_Key, _pXML_fm, _pXML_to, ref pErrCode, ref pMsg).ToList();

                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUN_GetAllowTransferLocation", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<SC_GetDeviceListResult> SC_GetDeviceList(SC_GetDeviceListRt pRt) {
            List<SC_GetDeviceListResult> _rtnList = null;
            try {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString)) {
                                      
                    _rtnList = _dc.SC_GetDeviceList(pRt.pCageCodeIn, pRt.pUsageType, pRt.pStatus).ToList();

                    return _rtnList;
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SC_GetDeviceList", _ex);
                throw new Exception(_ex.Message);
            }

        }

    }
}
