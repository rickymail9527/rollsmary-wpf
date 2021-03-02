using RollsMary.Data.Infos.Operate;
using RollsMary.Data.RequestModels.Operate;
using RollsMary.Wcf.Interfaces;
using RollsMary.Wcf.ResponseModels.Operate;
using System;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "OperateService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select OperateService.svc or OperateService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class OperateService : IOperateService {

        #region "Operate Requests"

        //public GetOperateTranDtlLstRp GetOperateTranDtlLst(GetOperateTranDtlRt rt) {
        //    GetOperateTranDtlLstRp _rp = new GetOperateTranDtlLstRp();
        //    try {
        //        if (rt.pCompNo < 0)
        //            throw new RequestException(ResultMsg.err_PARAMETER_ERROR.ToString());
        //        //Utils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        OperateTranInfo _info = new OperateTranInfo();
        //        List<spqOperateTranDtlListResult> _value = _info.GetOperateTranDtlLst(rt, ref _msg);
        //        if (_value != null && _value.Count > 0)
        //            _rp.wRecordCount = _value.FirstOrDefault().wRecordCount;
        //        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
        //        _rp.mLst = _value;
        //        if (!_msg.Equals(ResultMsg.OK.ToString())) {
        //            _rp.mLst = null;
        //        }
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetOperateTranDtlLst", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        _rp.mLst = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetOperateTranDtlLst", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.mLst = null;
        //    }
        //    return _rp;
        //}

        //public GetOperateTranRp GetOperateTranDtl(GetOperateTranDtlRt pRt) {
        //    GetOperateTranRp _rp = new GetOperateTranRp();
        //    try {
        //        //Utils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        OperateTranInfo _info = new OperateTranInfo();
        //        spqOperateTranDtlResult _value = _info.GetOperateTranDtl(pRt.pRowID, ref _msg);
        //        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
        //        _rp.mData = _value;
        //        if (!_msg.Equals(ResultMsg.OK.ToString())) {
        //            _rp.mData = null;
        //        }
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetOperateTranDtl", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        _rp.mData = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetOperateTranDtl", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.mData = null;
        //    }
        //    return _rp;
        //}

        //public GetOperateTranCompLstRp GetOperateTranCompLst(GetOperateTranCompRt pRt) {
        //    GetOperateTranCompLstRp _rp = new GetOperateTranCompLstRp();
        //    try {
        //        if (pRt.pOperateTranRID < -2) // -1 => all
        //            throw new RequestException(ResultMsg.err_PARAMETER_ERROR.ToString());

        //        //Utils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        OperateTranInfo _info = new OperateTranInfo();
        //        List<spqOperateTranCompListResult> _value = _info.GetOperateTranCompLst(pRt, ref _msg);
        //        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
        //        _rp.mLst = _value;
        //        if (!_msg.Equals(ResultMsg.OK.ToString())) {
        //            _rp.mLst = null;
        //        }
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetOperateTranCompLst", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        _rp.mLst = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetOperateTranCompLst", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.mLst = null;
        //    }
        //    return _rp;
        //}

        //public GetOperateCompByFiltersRp GetOperateCompLstByFilters(GetOperateCompByFiltersRt pRt) {
        //    GetOperateCompByFiltersRp _rp = new GetOperateCompByFiltersRp();
        //    try {
        //        string _msg = String.Empty;
        //        OperateTranInfo _info = new OperateTranInfo();
        //        List<spqOperateCompListByFiltersResult> _value = _info.GetOperateCompLstByFilter(pRt, ref _msg);
        //        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
        //        _rp.mLst = _value;
        //        if (!_msg.Equals(ResultMsg.OK.ToString())) {
        //            _rp.mLst = null;
        //        }
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
        //        if (string.IsNullOrWhiteSpace(re.errorLog))
        //            _exParam += ",@ip=" + re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetOperateCompLstByFilters", re, _exParam);
        //        _rp.msg = re.Message;
        //        _rp.mLst = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetOperateCompLstByFilters", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.mLst = null;
        //    }
        //    return _rp;
        //}

        //public GetOperateGameSiteLstRp GetOperateGameSiteLst() {
        //    GetOperateGameSiteLstRp _rp = new GetOperateGameSiteLstRp();
        //    try {
        //        //Utils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);
        //        string _msg = String.Empty;
        //        OperateTranInfo _info = new OperateTranInfo();
        //        List<spqOperateGameSiteListResult> _value = _info.GetOperateGameSiteLst(ref _msg);
        //        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
        //        _rp.mLst = _value;
        //        if (!_msg.Equals(ResultMsg.OK.ToString())) {
        //            _rp.mLst = null;
        //        }
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        //string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        //if (string.IsNullOrWhiteSpace(re.errorLog))
        //        //    _exParam += ",@ip=" + re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetOperateGameSiteLst", _re, "");
        //        _rp.msg = _re.Message;
        //        _rp.mLst = null;
        //    }
        //    catch (Exception _ex) {
        //        //string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetOperateGameSiteLst", _ex, "");
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.mLst = null;
        //    }
        //    return _rp;
        //}

        //public ActionOperateRp ActionOperate(ActionOperateRt pRt) {
        //    ActionOperateRp _rp = new ActionOperateRp();
        //    try {
        //        OperateTranInfo _info = new OperateTranInfo();
        //        string _msg = String.Empty;

        //        AgentInfo _agentInfo = new AgentInfo();
        //        long _newCustRID = _agentInfo.CheckForUpdateCustomer(pRt.pOperateTranDtl, pRt.bDelayTime);
        //        if (_newCustRID > 0)
        //            pRt.pOperateTranDtl.wCustomerRID = _newCustRID;

        //        long? _rid = null;
        //        spqOperateTranDtlListResult _tranDtl = null;
        //        int _rslt = _info.ActionOperate(pRt, "N", true, ref _tranDtl, ref _rid, ref _msg);
        //        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);

        //        _rp.msg = (_rslt == 0) ? "OK" : _msg;
        //        _rp.CurrentOperateTranDtl = _tranDtl;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_ActionOperate", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        //_rp.mLst = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_ActionOperate", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        //_rp.mLst = null;
        //    }
        //    //string _wsMsgStr = _wsMsg.wSuccess + _wsMsg.wMsg;
        //    return _rp;
        //}

        //public CheckOperateStatusBeforeSettleRp CheckOperateStatusBeforeSettle(CheckOperateStatusBeforeSettleRt pRt) {
        //    CheckOperateStatusBeforeSettleRp _rp = new CheckOperateStatusBeforeSettleRp();
        //    try {
        //        string _msg = String.Empty;
        //        OperateTranInfo _info = new OperateTranInfo();
        //        bool? _rslt = _info.CheckOperateStatusBeforeSettle(pRt, ref _msg);
        //        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
        //        _rp.Result = _rslt;
        //        _rp.msg = (_rslt == false) ? "" : _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_ActionGameSettle", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        //_rp.mLst = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_ActionGameSettle", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        //_rp.mLst = null;
        //    }
        //    return _rp;
        //}

        //public ActionGameSettleRp ActionGameSettle(ActionGameSettleRt pRt) {
        //    ActionGameSettleRp _rp = new ActionGameSettleRp();
        //    try {
        //        string _msg = String.Empty;
        //        OperateTranInfo _info = new OperateTranInfo();
        //        bool _rslt = _info.ActionGameSettle(pRt, true, ref _msg);
        //        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
        //        _rp.IsSuccess = _rslt;
        //        _rp.msg = _rslt ? "" : _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_ActionGameSettle", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        //_rp.mLst = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_ActionGameSettle", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        //_rp.mLst = null;
        //    }
        //    return _rp;
        //}

        //public ActionOperateTranDtlPhotoRp ActionOperateTranDtlPhotoInsert(ActionOperateTranDtlPhotoRt pRt) {
        //    ActionOperateTranDtlPhotoRp _rp = new ActionOperateTranDtlPhotoRp();
        //    try {
        //        string _msg = String.Empty;
        //        OperateTranInfo _info = new OperateTranInfo();
        //        bool _isSuccess = _info.ActionOperateTranDtlPhotoInsert(pRt);

        //        if (!_isSuccess)
        //            _msg = "FAIL";

        //        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
        //        _rp.IsSuccess = _isSuccess;
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_ActionOperateTranDtlPhotoInsert", _re, _exParam);
        //        _rp.msg = _re.Message;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_ActionOperateTranDtlPhotoInsert", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //    }
        //    return _rp;
        //}

        //public ActionOperateTranDtlPhotoRp ActionOperateTranDtlPhotoDelete(ActionOperateTranDtlPhotoRt pRt) {
        //    ActionOperateTranDtlPhotoRp _rp = new ActionOperateTranDtlPhotoRp();
        //    try {
        //        string _msg = String.Empty;
        //        OperateTranInfo _info = new OperateTranInfo();
        //        bool _isSuccess = _info.ActionOperateTranDtlPhotoDelete(pRt);

        //        if (!_isSuccess)
        //            _msg = "FAIL";

        //        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
        //        _rp.IsSuccess = _isSuccess;
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_ActionOperateTranDtlPhotoDelete", _re, _exParam);
        //        _rp.msg = _re.Message;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_ActionOperateTranDtlPhotoDelete", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //    }
        //    return _rp;
        //}

        //public GetOperateTranSettleLstRp GetOperateTranSettleLst(GetOperateTranSettleRt pRt) {
        //    GetOperateTranSettleLstRp _rp = new GetOperateTranSettleLstRp();
        //    try {
        //        if (pRt.pOperateTranRID < -2) // -1 => all
        //            throw new RequestException(ResultMsg.err_PARAMETER_ERROR.ToString());

        //        //Utils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        OperateTranInfo _info = new OperateTranInfo();
        //        List<spqOperateTranSettleListResult> _value = _info.GetOperateTranSettleLst(pRt, ref _msg);
        //        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
        //        _rp.mLst = _value;
        //        if (!_msg.Equals(ResultMsg.OK.ToString())) {
        //            _rp.mLst = null;
        //        }
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetOperateTranSettleLst", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        _rp.mLst = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetOperateTranSettleLst", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.mLst = null;
        //    }
        //    return _rp;
        //}

        //public GetOperateTranDtlPhotoRp GetOperateTranDtlPhotoLst(GetOperateTranDtlPhotoRt pRt) {
        //    GetOperateTranDtlPhotoRp _rp = new GetOperateTranDtlPhotoRp();
        //    try {
        //        if (pRt.pOperateTranDtlRID <= 0) // -1 => all
        //            throw new RequestException(ResultMsg.err_PARAMETER_ERROR.ToString());

        //        //Utils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        OperateTranInfo _info = new OperateTranInfo();
        //        List<spqOperateTranDtlPhotoListResult> _value = _info.GetOperateTranDtlPhotoLst(pRt, ref _msg);
        //        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
        //        _rp.mLst = _value;
        //        if (!_msg.Equals(ResultMsg.OK.ToString())) {
        //            _rp.mLst = null;
        //        }
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetOperateTranDtlPhotoLst", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        _rp.mLst = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetOperateTranDtlPhotoLst", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.mLst = null;
        //    }
        //    return _rp;
        //}

        //public GetOperateAgentCustomerRp GetOperateAgentCustomerLst(GetOperateAgentCustomerRt pRt) {
        //    GetOperateAgentCustomerRp _rp = new GetOperateAgentCustomerRp();
        //    try {
        //        if (string.IsNullOrEmpty(pRt.pAgentCodeIn))
        //            throw new RequestException(ResultMsg.err_PARAMETER_ERROR.ToString());

        //        //Utils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        OperateTranInfo _info = new OperateTranInfo();
        //        List<spqOperateAgentCustomerListResult> _value = _info.GetOperateAgentCustomerLst(pRt, ref _msg);
        //        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
        //        _rp.mLst = _value;
        //        if (!_msg.Equals(ResultMsg.OK.ToString())) {
        //            _rp.mLst = null;
        //        }
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetOperateAgentCustomerLst", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        _rp.mLst = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetOperateAgentCustomerLst", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.mLst = null;
        //    }
        //    return _rp;
        //}

        //public GetOperateSMSLstRp GetOperateSMSLst(GetOperateSMSRt rt) {
        //    GetOperateSMSLstRp _rp = new GetOperateSMSLstRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        OperateTranInfo _info = new OperateTranInfo();
        //        List<spqGetOperateSMSResult> _value = _info.GetOperateSMSLst(rt, ref _msg);
        //        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
        //        _rp.mLst = _value;
        //        if (_value != null) {
        //            _rp.wRecordCount = (_value.Count > 0) ? _value.FirstOrDefault().wRecordCount : 0;
        //        }
        //        if (!_msg.Equals(ResultMsg.OK.ToString())) {
        //            _rp.mLst = null;
        //        }
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetUserLst", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        _rp.mLst = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetUserLst", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.mLst = null;
        //    }
        //    return _rp;
        //}

        #endregion "Operate Requests"

        #region "Operate Company --- 營運公司管理"

        //public GetOperateCompRp GetOperateComp(OperateCompRt rt) {
        //    GetOperateCompRp _rp = new GetOperateCompRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        OperateCompInfo _info = new OperateCompInfo();
        //        List<spqOperateCompResult> _value = _info.GetOperateComp(rt, ref _msg);
        //        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
        //        _rp.mLst = _value;
        //        if (_value != null)
        //            _rp.wRecordCount = _value.FirstOrDefault().wRecordCount;
        //        if (!_msg.Equals(ResultMsg.OK.ToString())) {
        //            _rp.mLst = null;
        //        }
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetOperateComp", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        _rp.mLst = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetOperateComp", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.mLst = null;
        //    }
        //    return _rp;
        //}

        //public GetOperateCompDtlRp GetOperateCompDtl(OperateCompRt rt) {
        //    GetOperateCompDtlRp _rp = new GetOperateCompDtlRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        OperateCompInfo _info = new OperateCompInfo();
        //        List<spqOperateCompDtlResult> _value = _info.GetOperateCompDtl(rt, ref _msg);
        //        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
        //        _rp.mLst = _value;
        //        if (_value != null)
        //            _rp.wRecordCount = _value.FirstOrDefault().wRecordCount;
        //        if (!_msg.Equals(ResultMsg.OK.ToString())) {
        //            _rp.mLst = null;
        //        }
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetOperateCompDtl", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        _rp.mLst = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetOperateCompDtl", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.mLst = null;
        //    }
        //    return _rp;
        //}

        //public GetOperateCompCreditLstRp GetOperateCompCreditList(OperateCompCreditRt rt) {
        //    GetOperateCompCreditLstRp _rp = new GetOperateCompCreditLstRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        OperateCompInfo _info = new OperateCompInfo();
        //        List<spqOperateCompCreditListResult> _value = _info.GetOperateCompCreditList(rt, ref _msg);
        //        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
        //        _rp.mLst = _value;
        //        if (_value != null)
        //            _rp.wRecordCount = _value.FirstOrDefault().wRecordCount;
        //        if (!_msg.Equals(ResultMsg.OK.ToString())) {
        //            _rp.mLst = null;
        //        }
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetOperateCompCreditLst", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        _rp.mLst = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetOperateCompCreditLst", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.mLst = null;
        //    }
        //    return _rp;
        //}

        //public GetOperateCompCreditRp GetOperateCompCreditByRowID(GetOperateCompCreditRt rt) {
        //    GetOperateCompCreditRp _rp = new GetOperateCompCreditRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);
        //        OperateCompInfo _info = new OperateCompInfo();
        //        string _msg = string.Empty;
        //        _rp.OperateCompCredit = _info.GetOperateCompCreditByRowID(rt.pRowID, rt, ref _msg);
        //        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetOperateCompCreditLst", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        _rp.OperateCompCredit = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetOperateCompCreditLst", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.OperateCompCredit = null;
        //    }
        //    return _rp;
        //}

        ////public GetOperateCompCreditLstRp
        //public NewRowRp CreateOperateCompCredit(CreateOperateCompCreditRt rt) {
        //    NewRowRp _rp = new NewRowRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        OperateCompInfo _info = new OperateCompInfo();
        //        long _return = _info.CreateUpdOperateCompCredit(rt.pOperateCompCredit, rt, ref _msg);
        //        _rp.msg = DaoFactory.Instance.ReturnSuccessMsg(_return, _msg);
        //        _rp.NewRowID = _return;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_CreateOperateCompCredit", _re, _exParam);
        //        _rp.msg = _re.Message;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_CreateOperateCompCredit", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //    }
        //    return _rp;
        //}

        //public NewRowRp CreateUpdOperateComp(CreateOperateCompRt rt) {
        //    NewRowRp _rp = new NewRowRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        long? rowid = 0;
        //        OperateCompInfo _info = new OperateCompInfo();
        //        int _return = _info.CreateUpdOperateComp(rt.pOperateComp, rt, ref rowid, ref _msg);
        //        _rp.NewRowID = rowid == null ? 0 : rowid.Value;
        //        _rp.msg = DaoFactory.Instance.ReturnSuccessMsg(_return, _msg);
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_CreateUpdOperateComp", _re, _exParam);
        //        _rp.msg = _re.Message;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_CreateUpdOperateComp", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //    }
        //    return _rp;
        //}

        //public NewRowRp CreateUpdOperateCompDtl(CreateOperateCompDtlRt rt) {
        //    NewRowRp _rp = new NewRowRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);
        //        string _msg = String.Empty;
        //        long? newRowId = 0;
        //        OperateCompInfo _info = new OperateCompInfo();
        //        int _return = _info.CreateUpdOperateCompDtl(rt.pOperateCompDtl, rt, rt.pOperateAppsPwd, rt.pOperateBidPwd, ref newRowId, ref _msg);
        //        _rp.msg = DaoFactory.Instance.ReturnSuccessMsg(_return, _msg);
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_CreateUpdOperateCompDtl", _re, _exParam);
        //        _rp.msg = _re.Message;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_CreateUpdOperateCompDtl", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //    }
        //    return _rp;
        //}

        public GetOperateCompLstRp GetOperateCompLst(GetOperateCompLstRt pRt) {
            var _rp = new GetOperateCompLstRp();
            string _msg = string.Empty;

            try {
                OperateInfo _info = new OperateInfo();
                _rp.wLst = _info.GetOperateCompLst(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            }
            catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetOperateCompDtlRp GetOperateCompDtl(GetOperateCompDtlRt pRt) {
            var _rp = new GetOperateCompDtlRp();
            string _msg = string.Empty;

            try {
                OperateInfo _info = new OperateInfo();
                _rp.wLst = _info.GetOperateCompDtl(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            }
            catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetOperateCompRp SetOperateComp(SetOperateCompRt pRt) {
            var _rp = new SetOperateCompRp();
            string _msg = string.Empty;

            try {
                OperateInfo _info = new OperateInfo();
                _info.SetOperateComp(pRt, ref _msg);
                _rp.msg = _msg;
            }
            catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetOperateCompDtlRp GetOperateCompDtlByAgentCodeIn(GetOperateCompDtlRt pRt) {
            var _rp = new GetOperateCompDtlRp();
            string _msg = string.Empty;

            try {
                OperateInfo _info = new OperateInfo();
                _rp.wLst = _info.GetOperateCompDtlByAgentCodeIn(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            }
            catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ResponseModels.OnlyMsgRp SetOperateCompDtl(SetOperateCompDtlRt pRt) {
            var _rp = new ResponseModels.OnlyMsgRp();
            string _msg = string.Empty;

            try {
                OperateInfo _info = new OperateInfo();
                _info.SetOperateCompDtl(pRt, ref _msg);
                _rp.msg = _msg;
            }
            catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public ResponseModels.OnlyMsgRp SetOperateCompCredit(SetOperateCompCreditRt pRt) {
            var _rp = new ResponseModels.OnlyMsgRp();
            int? _errCode = 0;
            string _msg = string.Empty;

            try {
                OperateInfo _info = new OperateInfo();
                _info.SetOperateCompCredit(pRt,ref _errCode, ref _msg);
                _rp.msg = _msg;
            }
            catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetOperateCompCreditRp GetOperateCompCredit(GetOperateCompCreditRt pRt) {
            var _rp = new GetOperateCompCreditRp();
            string _msg = string.Empty;

            try {
                OperateInfo _info = new OperateInfo();
                _rp.wLst = _info.GetOperateCompCredit(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            }
            catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion "Operate Company --- 營運公司管理"



        public ResponseModels.OnlyMsgRp SetOperateTranSMS(SetOperateTranSMSRt pRt) {
            var _rp = new ResponseModels.OnlyMsgRp();
            int? _errCode = 0;
            string _msg = string.Empty;
            try {
                OperateInfo _info = new OperateInfo();
                _rp.msg = _info.SetOperateTranSMS(pRt, ref _errCode, ref _msg);
            }
            catch (Exception _ex) {
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
            }
            return _rp;
        }

        public ResponseModels.OnlyMsgRp GenOperateDailySMS(GenOperateDailySMSRt pRt) {
            var _rp = new ResponseModels.OnlyMsgRp();
            string _msg = string.Empty;
            try {
                OperateInfo _info = new OperateInfo();
                _rp.msg = _info.GenOperateDailySMS(pRt, ref _msg);
            }
            catch (Exception _ex) {
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
            }
            return _rp;
        }

        public ResponseModels.OnlyMsgRp SetProcessSMS(Share.Models.SMS.SetProcessSMSModel pRt) {
            ResponseModels.OnlyMsgRp _rp = new ResponseModels.OnlyMsgRp();
            int? pErrCode = 0;
            string _msg = string.Empty;
            try {
                RollsMary.Data.Infos.SMS.SMSInfo _info = new RollsMary.Data.Infos.SMS.SMSInfo();
                _rp.msg = _info.SetProcessSMS(pRt, ref pErrCode, ref _msg);
            }
            catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }
        //營運Db Join Rollsmary table相關的Function
        //營運相關的Table放到Rollsmary_Operate，有部分需要訪問Rollsmary的部分寫到以下(Left Join/Inner Join)
        #region 營運Db Join Rollsmary table相關的Function      

        

        //public Op_GetValue_GetOpUsr_ByKeyListRp Op_GetValue_GetOpUsr_ByKeyList(Op_GetValue_GetOpUsr_ByKeyListRt pRt, ref string _msg) {
        //    Op_GetValue_GetOpUsr_ByKeyListRp _rp = new Op_GetValue_GetOpUsr_ByKeyListRp();
        //    try {
        //        OperateInfo _info = new OperateInfo();

        //        Op_GetValue_GetOpUsr_ByKeyListRt _rt = new Op_GetValue_GetOpUsr_ByKeyListRt();
        //        pRt.pOpUsrKeyLstData.ForEach(r => _rt.pOpUsrKeyLstData.Add(new Data.DataContext.WebApiContext.Op_GetValue_GetOpUsr_ByKeyListResult() { RowID = r.RowID, wCName = r.wCName, wName = r.wName }));
        //        var _res = _info.Op_GetValue_GetOpUsr_ByKeyList(_rt, ref _msg);
        //        _res.ForEach(r => _rp.pOpUsrKeyLstData.Add(new Data.DataContext.WebApiContext.Op_GetValue_GetOpUsr_ByKeyListResult() { RowID = r.RowID, wCName = r.wCName, wName = r.wName }));
        //       // _rp.pOpUsrKeyLstData = _res;

        //    } catch (Exception _ex) {
        //        _msg = (_ex.Message ?? "") + (_msg ?? "");
        //    }
        //    return _rp;
        //}


        //public GetOpValue_OperateTranInOrUp_ByKeyListRp GetOpValue_OperateTranInOrUp_ByKeyList(GetOp_ByTableCodeKeyListRt pRt) {
        //    GetOpValue_OperateTranInOrUp_ByKeyListRp _rp = new GetOpValue_OperateTranInOrUp_ByKeyListRp();
        //    string _msg = string.Empty;
        //    try {
        //        OperateInfo _info = new OperateInfo();
        //        _rp.wLst = _info.GetOpValue_OperateTranInOrUp_ByKeyList(pRt, ref _msg);
        //        _rp.msg = _msg;
        //        _rp.wRecordCount = _rp.wLst.Count;

        //    } catch (Exception _ex) {
        //        _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
        //        _rp.wLst = null;
        //    }
        //    return _rp;
        //}

        //public GetOpValue_EOperateSettleProcess_ByKeyListRp GetOpValue_EOperateSettleProcess_ByKeyList(GetOp_ByTableCodeKeyListRt pRt) {
        //    GetOpValue_EOperateSettleProcess_ByKeyListRp _rp = new GetOpValue_EOperateSettleProcess_ByKeyListRp();
        //    string _msg = string.Empty;
        //    try {
        //        OperateInfo _info = new OperateInfo();
        //        _rp.wLst = _info.GetOpValue_EOperateSettleProcess_ByKeyList(pRt, ref _msg);
        //        _rp.msg = _msg;
        //        _rp.wRecordCount = _rp.wLst.Count;

        //    } catch (Exception _ex) {
        //        _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
        //        _rp.wLst = null;
        //    }
        //    return _rp;
        //}

        //public ResponseModels.OnlyMsgRp SetOpExt_EOperateTranInsertUpdate(SetOpExt_EOperateTranInsertUpdateRt pRt) {
        //    var _rp = new ResponseModels.OnlyMsgRp();
        //    int? _errCode = 0;
        //    string _msg = string.Empty;
        //    try {
        //        OperateInfo _info = new OperateInfo();
        //        _info.SetOpExt_EOperateTranInsertUpdate(pRt, ref _errCode, ref _msg);
        //        _rp.msg = _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //    }

        //    return _rp;
        //}

        //public ResponseModels.OnlyMsgRp SetOpExt_EOperateSettleProcess(SetOpExt_EOperateSettleProcessRt pRt) {
        //    var _rp = new ResponseModels.OnlyMsgRp();
        //    int? _errCode = 0;
        //    string _msg = string.Empty;
        //    try {
        //        OperateInfo _info = new OperateInfo();
        //        _info.SetOpExt_EOperateSettleProcess(pRt, ref _errCode, ref _msg);
        //        _rp.msg = _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //    }

        //    return _rp;
        //}

        #endregion 營運Db Join Rollsmary table相關的Function 
    }
}