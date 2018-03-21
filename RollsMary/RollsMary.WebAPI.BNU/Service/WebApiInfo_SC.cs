using AcsFabric.Data.Helper;
using RollsMary.Data.DataContext.CRMWebApiContext;
//using RollsMary.Data.RequestModels.WebApi;
//using RollsMary.Data.DataContext.WebApiContext;
//using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
//using RollsMary.WebAPI.SC.DataContext;
//using RollsMary.WebAPI.SC.DataContext.RequestModel;
//using RollsMary.WebAPI.SC.Models.RequestModel;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;
using static RollsMary.Share.Global.Variable;

namespace RollsMary.WebAPI.BNU.Service
{
    public partial class WebApiInfo {


        //public SC_GetAgentIVRResult SC_GetAgentIVR(string pAgentCodeIn) {
        //    List<SC_GetAgentIVRResult> _rtnList = new List<SC_GetAgentIVRResult>();

        //    try {
        //        using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString)) {
        //            _rtnList = _dc.SC_GetAgentIVR(pAgentCodeIn).ToList();

        //            if (_rtnList.Count() > 0) {
        //                return _rtnList.FirstOrDefault();
        //            } else {
        //                return null;
        //            }

        //        }
        //    } catch (Exception _ex) {
        //        AcsUtils.WriteEvtLog("SC_GetAgentIVR", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //public List<SC_SetRequestIDResult> SC_SetRequestID(string pData, string license_key, string pType, string pProcessType, string pAgentCodeIn, string pAgentCodeIn_Auth, string pReferGuid,
        //                                    ref int? pErrCode, ref string pMsg)
        //{
        //    List<SC_SetRequestIDResult> _rtnList = new List<SC_SetRequestIDResult>();
        //    try
        //    {
        //        using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString))
        //        {
        //            _rtnList = _dc.SC_SetRequestID(license_key, pType, pProcessType, pAgentCodeIn, pAgentCodeIn_Auth, pReferGuid, pData, "", ref pErrCode, ref pMsg).ToList();
        //        }

        //        WriteApiLog(99, "v1/SetRequestID", pData, "", "I", "SC", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
        //    }
        //    catch (Exception _ex)
        //    {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SC_SetRequestID", _ex);
        //        throw new Exception(_ex.Message);
        //    }

        //    return _rtnList;
        //}

        //public SC_GetRequestResult SC_GetRequest(long pRequestID)
        //{
        //    List<SC_GetRequestResult> _rtnList = new List<SC_GetRequestResult>();

        //    try
        //    {
        //        using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString))
        //        {
        //            _rtnList = _dc.SC_GetRequest(pRequestID).ToList();

        //            if (_rtnList.Count() > 0)
        //            {
        //                return _rtnList.FirstOrDefault();
        //            }
        //            else
        //            {
        //                return null;
        //            }

        //        }
        //    }
        //    catch (Exception _ex)
        //    {
        //        AcsUtils.WriteEvtLog("SC_GetRequest", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //public List<SC_SetVerifyAllPassResult> SC_SetVerifyAllPass(string pData, string license_key, string pType, long pRequestID, string pOneTimePassword, string pIVRPassword, ref int? pErrCode, ref string pMsg)
        //{
        //    List<SC_SetVerifyAllPassResult> _rtnList = new List<SC_SetVerifyAllPassResult>();
        //    try
        //    {
        //        using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString))
        //        {
        //            _rtnList = _dc.SC_SetVerifyAllPass(license_key, pType, pRequestID, pOneTimePassword, pIVRPassword, ref pErrCode, ref pMsg).ToList();
        //        }

        //        WriteApiLog(99, "v1/SetVerifyAllPass", pData, "", "I", "SC", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
        //    }
        //    catch (Exception _ex)
        //    {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SC_SetVerifyAllPass", _ex);
        //        throw new Exception(_ex.Message);
        //    }

        //    return _rtnList;
        //}

        //public List<DataContext.SC_SetGrpAdviceAndReqResult> SC_SetGrpAdviceAndReq(SC_SetGrpAdviceAndReqRt pRt, ref int? pErrCode, ref string pMsg)
        //{
        //    List<DataContext.SC_SetGrpAdviceAndReqResult> _rtnList = new List<DataContext.SC_SetGrpAdviceAndReqResult>();
        //    try
        //    {
        //        using (CRMApiSCDataContext _dc = new CRMApiSCDataContext(CRMConnectionString))
        //        {
        //            XElement _pXML_AdviceAndReq = null;
        //            string _XMLStr_AdviceAndReq = Transform.ToXML(pRt.Advice_Req_Data).InnerXml;
        //            _pXML_AdviceAndReq = XElement.Parse(_XMLStr_AdviceAndReq);

        //            XElement _pXML_TaskSheet = null;
        //            string _XMLStr_TaskSheet = Transform.ToXML(pRt.TaskSheet_Data).InnerXml;
        //            _pXML_TaskSheet = XElement.Parse(_XMLStr_TaskSheet);

        //            _rtnList = _dc.SC_SetGrpAdviceAndReq(_pXML_AdviceAndReq, _pXML_TaskSheet, ref pErrCode, ref pMsg).ToList();
        //        }
        //    }
        //    catch (Exception _ex)
        //    {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SC_SetGrpAdviceAndReq", _ex);
        //        throw new Exception(_ex.Message);
        //    }

        //    return _rtnList;
        //}

        //public List<DataContext.SC_SetComplaintAndFollowResult> SC_SetComplaintAndFollow(SC_SetComplaintAndFollowRt pRt, ref int? pErrCode, ref string pMsg)
        //{
        //    List<DataContext.SC_SetComplaintAndFollowResult> _rtnList = new List<DataContext.SC_SetComplaintAndFollowResult>();
        //    try
        //    {
        //        using (CRMApiSCDataContext _dc = new CRMApiSCDataContext(CRMConnectionString))
        //        {
        //            XElement _pXML_Complaint = null;
        //            string _XMLStr_Complaint = Transform.ToXML(pRt.Complaint_Data).InnerXml;
        //            _pXML_Complaint = XElement.Parse(_XMLStr_Complaint);

        //            XElement _pXML_Follow = null;
        //            string _XMLStr_Follow = Transform.ToXML(pRt.Follow_Data).InnerXml;
        //            _pXML_Follow = XElement.Parse(_XMLStr_Follow);

        //            _rtnList = _dc.SC_SetComplaintAndFollow(_pXML_Complaint, _pXML_Follow, ref pErrCode, ref pMsg).ToList();
        //        }
        //    }
        //    catch (Exception _ex)
        //    {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SC_SetComplaintAndFollow", _ex);
        //        throw new Exception(_ex.Message);
        //    }

        //    return _rtnList;
        //}

        //public List<SetApiAuthDoneResult> SetApiAuthDone(long pRequestID, string pGuid, char pIsSuccess, string pQueryStr, ref int? pErrCode, ref string pMsg)
        //{
        //    List<SetApiAuthDoneResult> _rtnList = new List<SetApiAuthDoneResult>();
        //    try
        //    {
        //        using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString))
        //        {
        //            _rtnList = _dc.SetApiAuthDone(pRequestID, pGuid, pIsSuccess, pQueryStr, ref pErrCode, ref pMsg).ToList();
        //        }

        //        if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
        //        {
        //            pMsg = "OK";
        //        }

        //    }
        //    catch (Exception _ex)
        //    {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SetApiAuthDone", _ex);
        //        throw new Exception(_ex.Message);
        //    }

        //    return _rtnList;
        //}


        ////// 1.1 直接授信信用額
        ////public List<SC_GetCreditLimitInfoResult> SC_GetCreditLimitInfo(SC_GetCreditLimitRt pRt, ref string pMsg) {
        ////    List<SC_GetCreditLimitInfoResult> _rtn = new List<SC_GetCreditLimitInfoResult>();
        ////    try {
        ////        using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString_api)) {
        ////            _rtn = _dc.SC_GetCreditLimitInfo(pRt.group_type).ToList();
        ////            pMsg = "OK";
        ////        }
        ////    } catch (Exception _ex) {
        ////        pMsg = _ex.Message;
        ////        AcsUtils.WriteEvtLog("SC_GetCreditLimitInfo", _ex);
        ////        throw new Exception(_ex.Message);
        ////    }
        ////    return _rtn;
        ////}

        //// 99.1 Sun Transfer Centre
        //public List<SUN_SetTransferCentreResult> SUN_SetTransferCentre(SUN_SetTransferCentreRt pRt, ref int? pErrCode, ref string pMsg)
        //{
        //    List<SUN_SetTransferCentreResult> _rtn = new List<SUN_SetTransferCentreResult>();
        //    try
        //    {
        //        using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString))
        //        {

        //            XElement _pXML_fm = null;
        //            string _XMLStr_fm = Transform.ToXML<SUNAppTransferModel>(pRt.pTransferModel_FM).InnerXml;
        //            _pXML_fm = XElement.Parse(_XMLStr_fm);


        //            XElement _pXML_to = null;
        //            string _XMLStr_to = Transform.ToXML<SUNAppTransferModel>(pRt.pTransferModel_TO).InnerXml;
        //            _pXML_to = XElement.Parse(_XMLStr_to);


        //            _rtn = _dc.SUN_SetTransferCentre(pRt.pLicense_Key, _pXML_fm, _pXML_to, pRt.pRequestID, ref pErrCode, ref pMsg).ToList();
        //        }
        //    }
        //    catch (Exception _ex)
        //    {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SUN_SetTransferCentre", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //    return _rtn;
        //}

        ////// 99.2 Sun Set IVR
        //public List<SUN_SetIVRResult> SUN_SetIVR(string pData, string license_key, XElement pXML, long pRequestID, ref int? pErrCode, ref string pMsg)
        //{
        //    List<SUN_SetIVRResult> _rtnList = new List<SUN_SetIVRResult>();
        //    try
        //    {
        //        using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString))
        //        {
        //            _rtnList = _dc.SUN_SetIVR(license_key, pXML, pRequestID, ref pErrCode, ref pMsg).ToList();
        //        }

        //        WriteApiLog(99, "v1/SUN_SetIVR", pData, pXML.ToString() + " RequestID=" + pRequestID.ToString(), "I", "SUN", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
        //    }
        //    catch (Exception _ex)
        //    {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SUN_SetIVR", _ex);
        //        throw new Exception(_ex.Message);
        //    }

        //    return _rtnList;
        //}


        //// 99.3 TG Set Exp Transfer
        //public List<TG_SetExpTransferResult> TG_SetExpTransfer(string pData, string license_key, XElement pXML, long pRequestID, ref int? pErrCode, ref string pMsg)
        //{
        //    List<TG_SetExpTransferResult> _rtnList = new List<TG_SetExpTransferResult>();
        //    try
        //    {
        //        using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString))
        //        {
        //            _rtnList = _dc.TG_SetExpTransfer(license_key, pXML, pRequestID, ref pErrCode, ref pMsg).ToList();
        //        }

        //        WriteApiLog(99, "v1/SetExpTransferBy", pData, pXML.ToString() + " RequestID=" + pRequestID.ToString(), "I", "TG", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
        //    }
        //    catch (Exception _ex)
        //    {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("TG_SetExpTransferBy", _ex);
        //        throw new Exception(_ex.Message);
        //    }

        //    return _rtnList;
        //}

        //public SC_GetTelRequestResult SC_GetTelRequest(string pGuid, ref int? pErrCode, ref string pMsg)
        //{
        //    SC_GetTelRequestResult _tr = new SC_GetTelRequestResult();
        //    try
        //    {
        //        using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString))
        //        {
        //            if (_tr == null)
        //            {
        //                pMsg = "Invalid GUID";
        //                pErrCode = 50001;

        //            }
        //            else
        //            {
        //                _tr = _dc.SC_GetTelRequest(pGuid).FirstOrDefault();
        //            }
        //        }
        //    }
        //    catch (Exception _ex)
        //    {
        //        pErrCode = 999;
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("TG_SetExpTransferBy", _ex);
        //        throw new Exception(_ex.Message);
        //    }

        //    return _tr;
        //}


        //public UpdateStatusResultModel SC_SetAppIVRStatus(string pActionName, string pStatus, string pStatusMessage, string pGuid, string pIVRVerify, string pIVRNew, string pPartialDigitStr, string pOriData, long pRequestID, string pLicenseKey, ref int pRtnCode, ref string pRtnMessage)
        //{
        //    // (_actionName == "IVR_PARTIAL" || _actionName == "IVR_CHANGE" || _actionName == "IVR_RESET"))
        //    UpdateStatusResultModel _rslt = new UpdateStatusResultModel();
        //    UpdateStatusModel _model = new UpdateStatusModel()
        //    {
        //        guid = pGuid,
        //        type = "CISCO"
        //    };

        //    _rslt.result = "0";

        //    XElement _XML = null;
        //    string _XMLStr = "";
        //    int? _code = -1;
        //    string _msg = "";

        //    SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
        //    _symCrpt.Salt = DbLang.wSalt;

        //    try
        //    {
        //        using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString))
        //        {
        //            _dc.CommandTimeout = 15;

        //            SC_GetTelRequestResult _tr = _dc.SC_GetTelRequest(pGuid).FirstOrDefault();

        //            if (_tr == null)
        //            {
        //                _rslt.msg = "Invalid GUID";
        //                _rslt.code = "50001";

        //                return _rslt;
        //            }

        //            _model.tel_ext = _tr.wTelExt_In;
        //            _model.datetime = DateTime.Now;

        //            if (pActionName == "IVR_PARTIAL")
        //            { //0000      
        //                if (pStatus == "0")
        //                {
        //                    GetAgent_ByKeyResult _a = _dc.GetAgent_ByKey(_tr.wAgentCodeIn).FirstOrDefault();
        //                    _model.pwd = pIVRVerify;

        //                    if (_a != null)
        //                    {

        //                        string _agentIVR = _symCrpt.Decrypt(_a.wIVRPwd);
        //                        if (string.IsNullOrEmpty(pPartialDigitStr))
        //                        {
        //                            if (_agentIVR == _symCrpt.Decrypt(pIVRVerify))
        //                            {
        //                                _model.status = "0007";
        //                                _rslt.result = "7";
        //                                _rslt.code = "0";
        //                                _rslt.msg = "";

        //                                pRtnCode = 0;
        //                                pRtnMessage = "IVR Verify Success";
        //                            }
        //                            else
        //                            {
        //                                _model.status = "0006";
        //                                _rslt.result = "6";
        //                                _rslt.code = "50001";
        //                                _rslt.msg = "Invalid PIN";

        //                                SetPushData(_model, _tr, _dc);

        //                                pRtnCode = 20001001;
        //                                pRtnMessage = "IVR Verify Failed";
        //                                //SetApiAuthDone(pRequestID, "", 'N', pOriData, ref _code, ref _msg);
        //                                return _rslt;
        //                            }
        //                        }
        //                        else
        //                        {
        //                            bool _partial_pass = true;
        //                            int _partial_index = 0;
        //                            string _decryptedPwd = _symCrpt.Decrypt(pIVRVerify);

        //                            string[] _digitArr = pPartialDigitStr.Split('-');

        //                            if (_digitArr.Count() > 0)
        //                            {
        //                                foreach (string item in pPartialDigitStr.Split('-'))
        //                                {
        //                                    if (_decryptedPwd.Substring(_partial_index, 1) != _agentIVR.Substring(int.Parse(item) - 1, 1))
        //                                    {
        //                                        _partial_pass = false;
        //                                    }
        //                                    _partial_index = _partial_index + 1;
        //                                }
        //                            }
        //                            else
        //                            {
        //                                _partial_pass = false;
        //                            }

        //                            if (!_partial_pass)
        //                            {
        //                                _model.status = "0006";
        //                                _rslt.result = "6";
        //                                _rslt.code = "50001";
        //                                _rslt.msg = "Invalid PIN";

        //                                SetPushData(_model, _tr, _dc);

        //                                pRtnCode = 20001001;
        //                                pRtnMessage = "IVR Verify Failed";
        //                                //SetApiAuthDone(pRequestID, "", 'N', pOriData, ref _code, ref _msg);

        //                                return _rslt;
        //                            }
        //                            else
        //                            {
        //                                _model.status = "0007";
        //                                _rslt.result = "7";
        //                                _rslt.code = "0";
        //                                _rslt.msg = "";

        //                                pRtnCode = 0;
        //                                pRtnMessage = "IVR Verify Success";
        //                            }
        //                        }
        //                    }
        //                    else
        //                    {
        //                        _model.status = "0006";
        //                        _rslt.result = "6";
        //                        _rslt.code = "50001";
        //                        _rslt.msg = "Invalid Agent";

        //                        SetPushData(_model, _tr, _dc);

        //                        pRtnCode = 20001001;
        //                        pRtnMessage = "IVR Verify Failed";
        //                        //SetApiAuthDone(pRequestID, "", 'N', pOriData, ref _code, ref _msg);

        //                        return _rslt;
        //                    }
        //                }
        //                else
        //                {
        //                    _model.status = pStatus;
        //                    _rslt.result = "6";
        //                    _rslt.code = "50001";
        //                    _rslt.msg = pStatusMessage;

        //                    SetPushData(_model, _tr, _dc, pStatusMessage);

        //                    pRtnCode = 20001001;
        //                    pRtnMessage = "IVR Verify Failed";

        //                    return _rslt;
        //                }
        //            }
        //            else if (pActionName == "IVR_RESET")
        //            { //0001                        
        //                if (string.IsNullOrEmpty(pIVRNew))
        //                {
        //                    _model.status = "0004";
        //                    _rslt.result = "6";
        //                    _rslt.code = "50001";
        //                    _rslt.msg = "PIN cannot be null or empty";

        //                    SetPushData(_model, _tr, _dc);

        //                    pRtnCode = 20001002;
        //                    pRtnMessage = "PIN cannot be null or empty";
        //                    SetApiAuthDone(pRequestID, "", 'N', pOriData, ref _code, ref _msg);

        //                    return _rslt;
        //                }

        //                ENUM_PWD_FORMAT_RESULT _formatRslt = Func.Check_PWDFormat(pIVRNew);
        //                if (_formatRslt != ENUM_PWD_FORMAT_RESULT.PWD_OK)
        //                {
        //                    _model.status = _formatRslt == ENUM_PWD_FORMAT_RESULT.PWD_TOO_LONG ? "2005" : _formatRslt == ENUM_PWD_FORMAT_RESULT.PWD_TOO_SHORT ? "2004" : "0004";
        //                    _rslt.result = "6";
        //                    _rslt.code = "50001";
        //                    _rslt.msg = "PIN should be 6 to 10 number";

        //                    SetPushData(_model, _tr, _dc);

        //                    pRtnCode = 20001003;
        //                    pRtnMessage = "PIN should be 6 to 10 number";
        //                    SetApiAuthDone(pRequestID, "", 'N', pOriData, ref _code, ref _msg);

        //                    return _rslt;
        //                }

        //                GetAgent_ByKeyResult _a = _dc.GetAgent_ByKey(_tr.wAgentCodeIn).FirstOrDefault();

        //                if (_a != null)
        //                {
        //                    //_a.wIVRPwd = _symCrpt.Encrypt(pIVRNew);

        //                    List<SetIVRModel> _aList = new List<SetIVRModel>();
        //                    _aList.Add(new SetIVRModel() { wAgentCodeIn = _tr.wAgentCodeIn, wIVR_Old = pIVRVerify, wIVR_New = _symCrpt.Encrypt(pIVRNew), wIVR_Confirm = _symCrpt.Encrypt(pIVRNew) });

        //                    _XMLStr = Transform.ToXML<SetIVRModel>(_aList).InnerXml;
        //                    _XML = XElement.Parse(_XMLStr);

        //                    _code = -1;
        //                    _msg = "";

        //                    _dc.SUN_SetIVR(pLicenseKey, _XML, pRequestID, ref _code, ref _msg);

        //                    if (_code == 0)
        //                    {
        //                        _model.status = "0005";
        //                        _rslt.code = "0";
        //                        _rslt.msg = "";

        //                        pRtnCode = 0;
        //                        pRtnMessage = "IVR Reset Success";

        //                    }
        //                    else
        //                    {
        //                        _model.status = "0004";
        //                        _rslt.result = "6";
        //                        _rslt.code = "70001";
        //                        _rslt.msg = "Cannot save PIN";

        //                        SetPushData(_model, _tr, _dc);

        //                        pRtnCode = 20001004;
        //                        pRtnMessage = "Cannot save PIN";
        //                        SetApiAuthDone(pRequestID, "", 'N', pOriData, ref _code, ref _msg);

        //                        return _rslt;
        //                    }
        //                }
        //                else
        //                {
        //                    _model.status = "0004";
        //                    _rslt.result = "6";
        //                    _rslt.code = "50001";
        //                    _rslt.msg = "Invalid Agent";

        //                    SetPushData(_model, _tr, _dc);

        //                    pRtnCode = 20001005;
        //                    pRtnMessage = "IVR Reset Failed -- invalid agent";
        //                    SetApiAuthDone(pRequestID, "", 'N', pOriData, ref _code, ref _msg);

        //                    return _rslt;
        //                }
        //            }
        //            else if (pActionName == "IVR_CHANGE")
        //            { //0009                       
        //                if (string.IsNullOrEmpty(pIVRNew))
        //                {
        //                    _model.status = "0014";
        //                    _rslt.result = "6";
        //                    _rslt.code = "50001";
        //                    _rslt.msg = "PIN cannot be null or empty";

        //                    SetPushData(_model, _tr, _dc);

        //                    pRtnCode = 20001002;
        //                    pRtnMessage = "IVR Change Failed -- Pwd cannot be empty";
        //                    SetApiAuthDone(pRequestID, "", 'N', pOriData, ref _code, ref _msg);

        //                    return _rslt;
        //                }

        //                ENUM_PWD_FORMAT_RESULT _formatRslt = Func.Check_PWDFormat(pIVRNew);
        //                if (_formatRslt != ENUM_PWD_FORMAT_RESULT.PWD_OK)
        //                {
        //                    _model.status = _formatRslt == ENUM_PWD_FORMAT_RESULT.PWD_TOO_LONG ? "2005" : _formatRslt == ENUM_PWD_FORMAT_RESULT.PWD_TOO_SHORT ? "2004" : "0014";
        //                    _rslt.result = "6";
        //                    _rslt.code = "50001";
        //                    _rslt.msg = "PIN should be 6 to 10 number";

        //                    SetPushData(_model, _tr, _dc);

        //                    pRtnCode = 20001003;
        //                    pRtnMessage = "IVR Change Failed -- PIN should be 6 to 10 number";
        //                    SetApiAuthDone(pRequestID, "", 'N', pOriData, ref _code, ref _msg);

        //                    return _rslt;
        //                }

        //                GetAgent_ByKeyResult _a = _dc.GetAgent_ByKey(_tr.wAgentCodeIn).FirstOrDefault();

        //                if (_a != null)
        //                {
        //                    //_a.wIVRPwd = _symCrpt.Encrypt(pIVRNew);

        //                    List<SetIVRModel> _aList = new List<SetIVRModel>();
        //                    _aList.Add(new SetIVRModel() { wAgentCodeIn = _tr.wAgentCodeIn, wIVR_Old = pIVRVerify, wIVR_New = _symCrpt.Encrypt(pIVRNew), wIVR_Confirm = _symCrpt.Encrypt(pIVRNew) });

        //                    _XMLStr = Transform.ToXML<SetIVRModel>(_aList).InnerXml;
        //                    _XML = XElement.Parse(_XMLStr);

        //                    _code = -1;
        //                    _msg = "";

        //                    _dc.SUN_SetIVR(pLicenseKey, _XML, pRequestID, ref _code, ref _msg);

        //                    if (_code == 0)
        //                    {
        //                        _model.status = "0015";
        //                        _rslt.code = "0";
        //                        _rslt.msg = "";

        //                        pRtnCode = 0;
        //                        pRtnMessage = "IVR Update Success";
        //                    }
        //                    else
        //                    {
        //                        _model.status = "0014";
        //                        _rslt.result = "6";
        //                        _rslt.code = "70001";
        //                        _rslt.msg = "Cannot save PIN";

        //                        SetPushData(_model, _tr, _dc);

        //                        pRtnCode = 20001004;
        //                        pRtnMessage = "IVR Change Failed -- Cannot save PIN";
        //                        SetApiAuthDone(pRequestID, "", 'N', pOriData, ref _code, ref _msg);

        //                        return _rslt;
        //                    }
        //                }
        //                else
        //                {
        //                    _model.status = "0014";
        //                    _rslt.result = "6";
        //                    _rslt.code = "50001";
        //                    _rslt.msg = "Invalid Agent";

        //                    SetPushData(_model, _tr, _dc);

        //                    pRtnCode = 20001005;
        //                    pRtnMessage = "IVR Change Failed -- Invalid Agent";
        //                    SetApiAuthDone(pRequestID, "", 'N', pOriData, ref _code, ref _msg);

        //                    return _rslt;
        //                }
        //            }

        //            //Set ePushData
        //            SetPushData(_model, _tr, _dc);

        //            SetApiAuthDone(pRequestID, "", 'Y', pOriData, ref _code, ref _msg);

        //            _rslt.code = (_code ?? 0).ToString();
        //            _rslt.msg = _msg ?? "";
        //        }
        //    }
        //    catch (Exception _ex)
        //    {
        //        _rslt.result = "0";
        //        _rslt.code = _ex.Data.Contains("HelpLink.EvtID") ? _ex.Data["HelpLink.EvtID"].ToString() : "70001";
        //        _rslt.msg = _ex.Message;
        //    }

        //    return _rslt;
        //}


        //public List<SC_SetResetOTPResult> SC_SetResetOTP(string license_key, string pType, long pRequestID, ref int? pErrCode, ref string pMsg)
        //{
        //    List<SC_SetResetOTPResult> _rtnList = new List<SC_SetResetOTPResult>();
        //    try
        //    {
        //        using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString))
        //        {
        //            _rtnList = _dc.SC_SetResetOTP(license_key, pType, pRequestID, "", ref pErrCode, ref pMsg).ToList();
        //        }

        //        WriteApiLog(99, "v1/SetResetOTP", pRequestID.ToString(), "", "I", "SC", string.Concat("ErrorCode : ", pErrCode, " Msg : ", pMsg), 0, "C");
        //    }
        //    catch (Exception _ex)
        //    {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SC_SetResetOTP", _ex);
        //        throw new Exception(_ex.Message);
        //    }

        //    return _rtnList;
        //}

        //public SC_GetRequestIDRemainTimeResult SC_GetRequestIDRemainTime(Models.RequestModel.SC_GetRequestIDRemainTimeRt pRt, ref int? pCode, ref string pMsg)
        //{
        //    SC_GetRequestIDRemainTimeResult _rtn = new SC_GetRequestIDRemainTimeResult();
        //    try
        //    {
        //        using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString_api))
        //        {
        //            _rtn = _dc.SC_GetRequestIDRemainTime(pRt.RequestId, ref pCode, ref pMsg).FirstOrDefault();
        //        }
        //    }
        //    catch (Exception _ex)
        //    {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SC_GetRequestIDRemainTime", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //    return _rtn;
        //}

        //public List<DataContext.SC_GetServiceCounterResult> SC_GetServiceCounter(SC_GetServiceCounterRt pRt, ref int? pCode, ref string pMsg)
        //{
        //    List<DataContext.SC_GetServiceCounterResult> _rtn = new List<DataContext.SC_GetServiceCounterResult>();
        //    try
        //    {
        //        using (CRMApiSCDataContext _dc = new CRMApiSCDataContext(CRMConnectionString))
        //        {
        //            _rtn = _dc.SC_GetServiceCounter(pRt.wName, ref pCode, ref pMsg).ToList();
        //            pMsg = "OK";
        //        }
        //    }
        //    catch (Exception _ex)
        //    {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SC_GetServiceCounter", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //    return _rtn;
        //}

        //public List<DataContext.SC_GetDepartmentResult> SC_GetDepartment(SC_GetDepartmentRt pRt, ref int? pCode, ref string pMsg)
        //{
        //    List<DataContext.SC_GetDepartmentResult> _rtn = new List<DataContext.SC_GetDepartmentResult>();
        //    try
        //    {
        //        using (CRMApiSCDataContext _dc = new CRMApiSCDataContext(CRMConnectionString))
        //        {
        //            _rtn = _dc.SC_GetDepartment(pRt.wCode, pRt.wLangCd ?? "zh-tw", ref pCode, ref pMsg).ToList();
        //            pMsg = "OK";
        //        }
        //    }
        //    catch (Exception _ex)
        //    {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SC_GetDepartment", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //    return _rtn;
        //}

        //public List<DataContext.SC_GetUserListResult> SC_GetUserList(SC_GetUserListRt pRt, ref int? pCode, ref string pMsg)
        //{
        //    List<DataContext.SC_GetUserListResult> _rtn = new List<DataContext.SC_GetUserListResult>();
        //    try
        //    {
        //        using (CRMApiSCDataContext _dc = new CRMApiSCDataContext(CRMConnectionString))
        //        {
        //            _rtn = _dc.SC_GetUserList(pRt.wADAccount, pRt.wLangCd ?? "zh-tw", ref pCode, ref pMsg).ToList();
        //            pMsg = "OK";
        //        }
        //    }
        //    catch (Exception _ex)
        //    {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SC_GetUserList", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //    return _rtn;
        //}

        //public List<DataContext.SC_GetLookUpByTypeListResult> SC_GetLookUpByTypeList(SC_GetLookUpByTypeListRt pRt, ref int? pCode, ref string pMsg)
        //{
        //    List<DataContext.SC_GetLookUpByTypeListResult> _rtn = new List<DataContext.SC_GetLookUpByTypeListResult>();
        //    try
        //    {
        //        using (CRMApiSCDataContext _dc = new CRMApiSCDataContext(CRMConnectionString))
        //        {
        //            XElement _pXML = null;
        //            string _XMLStr = Transform.ToXML(pRt.Type_Data).InnerXml;
        //            _pXML = XElement.Parse(_XMLStr);

        //            _rtn = _dc.SC_GetLookUpByTypeList(_pXML, pRt.wLangCd ?? "zh-tw", ref pCode, ref pMsg).ToList();
        //            pMsg = "OK";
        //        }
        //    }
        //    catch (Exception _ex)
        //    {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SC_GetLookUpByTypeList", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //    return _rtn;
        //}

        //public List<DataContext.SC_GetTaskSheetTypeListResult> SC_GetTaskSheetTypeList(SC_GetTaskSheetTypeRt pRt, ref int? pCode, ref string pMsg)
        //{
        //    List<DataContext.SC_GetTaskSheetTypeListResult> _rtn = new List<DataContext.SC_GetTaskSheetTypeListResult>();
        //    try
        //    {
        //        using (CRMApiSCDataContext _dc = new CRMApiSCDataContext(CRMConnectionString))
        //        {
        //            _rtn = _dc.SC_GetTaskSheetTypeList(pRt.wDepartmentCode, pRt.wLangCd ?? "zh-tw", ref pCode, ref pMsg).ToList();
        //            pMsg = "OK";
        //        }
        //    }
        //    catch (Exception _ex)
        //    {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SC_GetTaskSheetTypeList", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //    return _rtn;
        //}

        //public List<DataContext.SC_GetCompanyListResult> SC_GetCompanyList(SC_GetCompanyListRt pRt, ref int? pCode, ref string pMsg)
        //{
        //    List<DataContext.SC_GetCompanyListResult> _rtn = new List<DataContext.SC_GetCompanyListResult>();
        //    try
        //    {
        //        using (CRMApiSCDataContext _dc = new CRMApiSCDataContext(CRMConnectionString))
        //        {
        //            _rtn = _dc.SC_GetCompanyList(pRt.wLangCd ?? "zh-tw", ref pCode, ref pMsg).ToList();
        //            pMsg = "OK";
        //        }
        //    }
        //    catch (Exception _ex)
        //    {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SC_GetCompanyList", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //    return _rtn;
        //}

        //public List<DataContext.SC_GetAdviceAndReqResult> SC_GetAdviceAndReq(SC_GetAdviceAndReqRt pRt, ref int? pCode, ref string pMsg)
        //{
        //    List<DataContext.SC_GetAdviceAndReqResult> _rtn = new List<DataContext.SC_GetAdviceAndReqResult>();
        //    try
        //    {
        //        using (CRMApiSCDataContext _dc = new CRMApiSCDataContext(CRMConnectionString))
        //        {
        //            _rtn = _dc.SC_GetAdviceAndReq(pRt.RowID, ref pCode, ref pMsg).ToList();
        //            pMsg = "OK";
        //        }
        //    }
        //    catch (Exception _ex)
        //    {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SC_GetAdviceAndReq", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //    return _rtn;
        //}

        //public List<DataContext.SC_GetTaskSheetByRelatedRidResult> SC_GetTaskSheetByRelatedRid(SC_GetTaskSheetByRelatedRidRt pRt, ref int? pCode, ref string pMsg)
        //{
        //    List<DataContext.SC_GetTaskSheetByRelatedRidResult> _rtn = new List<DataContext.SC_GetTaskSheetByRelatedRidResult>();
        //    try
        //    {
        //        using (CRMApiSCDataContext _dc = new CRMApiSCDataContext(CRMConnectionString))
        //        {
        //            _rtn = _dc.SC_GetTaskSheetByRelatedRid(pRt.pRelatedType, pRt.pRelatedRid, ref pCode, ref pMsg).ToList();
        //            pMsg = "OK";
        //        }
        //    }
        //    catch (Exception _ex)
        //    {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SC_GetTaskSheetByRelatedRid", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //    return _rtn;
        //}

        //public List<DataContext.SC_GetComplaintResult> SC_GetComplaint(SC_GetComplaintRt pRt, ref int? pCode, ref string pMsg)
        //{
        //    List<DataContext.SC_GetComplaintResult> _rtn = new List<DataContext.SC_GetComplaintResult>();
        //    try
        //    {
        //        using (CRMApiSCDataContext _dc = new CRMApiSCDataContext(CRMConnectionString))
        //        {
        //            _rtn = _dc.SC_GetComplaint(pRt.RowID, ref pCode, ref pMsg).ToList();
        //            pMsg = "OK";
        //        }
        //    }
        //    catch (Exception _ex)
        //    {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SC_GetComplaint", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //    return _rtn;
        //}

        //public List<DataContext.SC_GetComplaintFollowByComplaintRidResult> SC_GetComplaintFollowByComplaintRid(SC_GetComplaintFollowByComplaintRidRt pRt, ref int? pCode, ref string pMsg)
        //{
        //    List<DataContext.SC_GetComplaintFollowByComplaintRidResult> _rtn = new List<DataContext.SC_GetComplaintFollowByComplaintRidResult>();
        //    try
        //    {
        //        using (CRMApiSCDataContext _dc = new CRMApiSCDataContext(CRMConnectionString))
        //        {
        //            _rtn = _dc.SC_GetComplaintFollowByComplaintRid(pRt.pComplaintRid, ref pCode, ref pMsg).ToList();
        //            pMsg = "OK";
        //        }
        //    }
        //    catch (Exception _ex)
        //    {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SC_GetComplaintFollowByComplaintRid", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //    return _rtn;
        //}

        ////public List<SC_GetCallerInfoResult> SC_GetCallerInfo(SC_GetCallerInfoRt pRt, ref int? pCode, ref string pMsg) {
        ////    List<SC_GetCallerInfoResult> _rtn = new List<SC_GetCallerInfoResult>();
        ////    try {
        ////        using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString_api)) {
        ////            _rtn = _dc.SC_GetCallerInfo(pRt.dial_code, pRt.Tel).ToList();
        ////            pMsg = "OK";
        ////        }
        ////    } catch (Exception _ex) {
        ////        pMsg = _ex.Message;
        ////        AcsUtils.WriteEvtLog("SC_GetCallerInfo", _ex);
        ////        throw new Exception(_ex.Message);
        ////    }
        ////    return _rtn;
        ////}

        //public SC_SetResetAgentLockResult SC_SetResetAgentLock(string pAgentCodeIn, string pAgentCodeIn_Auth, ref int? pErrCode, ref string pMsg)
        //{
        //    SC_SetResetAgentLockResult _tr = new SC_SetResetAgentLockResult();
        //    try
        //    {
        //        using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString))
        //        {

        //            _tr = _dc.SC_SetResetAgentLock(pAgentCodeIn, pAgentCodeIn_Auth, ref pErrCode, ref pMsg).FirstOrDefault();


        //        }
        //    }
        //    catch (Exception _ex)
        //    {
        //        pErrCode = 999;
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SC_SetResetAgentLock", _ex);
        //        throw new Exception(_ex.Message);
        //    }

        //    return _tr;
        //}


    }
}