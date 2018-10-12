using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Data.Infos.WebApi;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Web.Script.Services;
using System.Web.Services;

namespace RollsMary.WebAPI.OP.WebServices {
    /// <summary>
    /// 用於營運管理Operate(RollsMary.Data) Call  RollsMary db
    /// 因為 RollsMary_Operate db放到跟RollsMary db不同的Db 服務器，
    /// 兩者之間不能直接訪問, Operate可以通過Service(IIS)的方式訪問 RollsMary db.
    /// </summary>
    [WebService(Namespace = "http://tempuri.org/")]
    [WebServiceBinding(ConformsTo = WsiProfiles.BasicProfile1_1)]
    [ScriptService]
    [System.ComponentModel.ToolboxItem(false)]
    // To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line. 
    // [System.Web.Script.Services.ScriptService]
    public class Operate : System.Web.Services.WebService {

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetAgent_ByKeyLstResult> OP_GetAgent_ByKeyLst(OP_GetAgent_ByKeyLstRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
            List<OP_GetAgent_ByKeyLstResult> _rtnList = _webApiInfo.OP_GetAgent_ByKeyLst(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetValue_GetEnquiryTranLogResult> OP_GetValue_GetEnquiryTranLog(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
            List<OP_GetValue_GetEnquiryTranLogResult> _rtnList = _webApiInfo.OP_GetValue_GetEnquiryTranLog(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetValue_EOperateSettleProcessResult> OP_GetValue_EOperateSettleProcess(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
            List<OP_GetValue_EOperateSettleProcessResult> _rtnList = _webApiInfo.OP_GetValue_EOperateSettleProcess(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public int OP_SetExt_EOperateSettleProcess(OP_SetExt_EOperateSettleProcessRt pRt, ref int? pErrCode, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
            int _rtn = _webApiInfo.OP_SetExt_EOperateSettleProcess(pRt, ref pErrCode, ref pMsg);
            return _rtn;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetValue_OperateTranInOrUpResult> OP_GetValue_OperateTranInOrUp(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
            List<OP_GetValue_OperateTranInOrUpResult> _rtnList = _webApiInfo.OP_GetValue_OperateTranInOrUp(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public int OP_SetExt_EOperateTranInsertUpdate(OP_SetExt_EOperateTranInsertUpdateRt pRt, ref int? pGameSiteCode, ref string pLocationCode, ref long? pNewLocaionGrpRid, ref int? pErrCode, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
            int _rtn = _webApiInfo.OP_SetExt_EOperateTranInsertUpdate(pRt, ref pGameSiteCode, ref pLocationCode, ref pNewLocaionGrpRid, ref pErrCode, ref pMsg);
            return _rtn;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetValue_OperateTranDtlResult> OP_GetValue_OperateTranDtl(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
            List<OP_GetValue_OperateTranDtlResult> _rtnList = _webApiInfo.OP_GetValue_OperateTranDtl(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public long? OP_CheckForUpdateCustomer(OP_CheckForUpdateCustomerRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtn = 0;
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
            _rtn = _webApiInfo.OP_CheckForUpdateCustomer(pRt, ref pErrCode, ref pMsg);
            return _rtn;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetSysTableByTypeResult> OP_GetSysTableByType(OP_GetSysTableByTypeRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
            List<OP_GetSysTableByTypeResult> _rtnList = _webApiInfo.OP_GetSysTableByType(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetValue_OperateCompDtlResult> OP_GetValue_OperateCompDtl(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
            List<OP_GetValue_OperateCompDtlResult> _rtnList = _webApiInfo.OP_GetValue_OperateCompDtl(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetSMSLvl1TemplateResult> OP_GetSMSLvl1Template(OP_GetSMSLvlTemplateRt pRt, ref string pMsg) {
            WebApiInfo _info = new WebApiInfo();
            List<OP_GetSMSLvl1TemplateResult> _rtnList = _info.OP_GetSMSLvl1Template(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetSMSLvl2TemplateResult> OP_GetSMSLvl2Template(OP_GetSMSLvlTemplateRt pRt, ref string pMsg) {
            WebApiInfo _info = new WebApiInfo();
            List<OP_GetSMSLvl2TemplateResult> _rtnList = _info.OP_GetSMSLvl2Template(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetSMSLvl3TemplateResult> OP_GetSMSLvl3Template(OP_GetSMSLvlTemplateRt pRt, ref string pMsg) {
            WebApiInfo _info = new WebApiInfo();
            List<OP_GetSMSLvl3TemplateResult> _rtnList = _info.OP_GetSMSLvl3Template(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetAgent_ByKeyResult> OP_GetAgent_ByKey(OP_GetAgent_ByKeyRt pRt, ref string pMsg) {
            WebApiInfo _info = new WebApiInfo();
            List<OP_GetAgent_ByKeyResult> _rtnList = _info.OP_GetAgent_ByKey(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetAgentLevelLst_ByAgentCodeInResult> OP_GetAgentLevelLst_ByAgentCodeIn(OP_GetAgentLevelLst_ByAgentCodeInRt pRt, ref string pMsg) {
            WebApiInfo _info = new WebApiInfo();
            List<OP_GetAgentLevelLst_ByAgentCodeInResult> _rtnList = _info.OP_GetAgentLevelLst_ByAgentCodeIn(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetValue_SMSOperateShareTelResult> OP_GetValue_SMSOperateShareTel(OP_GetValue_SMSOperateShareTelRt pRt, ref string pMsg) {
            WebApiInfo _info = new WebApiInfo();
            List<OP_GetValue_SMSOperateShareTelResult> _rtnList = _info.OP_GetValue_SMSOperateShareTel(pRt, ref pMsg);
            return _rtnList;
        }



        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetCompEnquiryTelResult> OP_GetCompEnquiryTel(OP_GetCompEnquiryTelRt pRt, ref string pMsg) {
            WebApiInfo _info = new WebApiInfo();
            List<OP_GetCompEnquiryTelResult> _rtnList = _info.OP_GetCompEnquiryTel(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetUsrSMSTelResult> OP_GetUsrSMSTel(OP_GetUsrSMSTelRt pRt, ref string pMsg) {
            WebApiInfo _info = new WebApiInfo();
            List<OP_GetUsrSMSTelResult> _rtnList = _info.OP_GetUsrSMSTel(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetUsrSMSGroupBySMSTypeResult> OP_GetUsrSMSGroupBySMSType(OP_GetUsrSMSGroupBySMSTypeRt pRt, ref string pMsg) {
            WebApiInfo _info = new WebApiInfo();
            List<OP_GetUsrSMSGroupBySMSTypeResult> _rtnList = _info.OP_GetUsrSMSGroupBySMSType(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetUsrSMSTel_ForManageResult> OP_GetUsrSMSTel_ForManage(OP_GetUsrSMSTel_ForManageRt pRt, ref string pMsg) {
            WebApiInfo _info = new WebApiInfo();
            List<OP_GetUsrSMSTel_ForManageResult> _rtnList = _info.OP_GetUsrSMSTel_ForManage(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetValue_SMSOperateCustStatusResult> OP_GetValue_SMSOperateCustStatus(OP_GetValue_SMSOperateCustStatusRt pRt, ref string pMsg) {
            WebApiInfo _info = new WebApiInfo();
            List<OP_GetValue_SMSOperateCustStatusResult> _rtnList = _info.OP_GetValue_SMSOperateCustStatus(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetSysTable_ByItemCodeResult> OP_GetSysTable_ByItemCode(OP_GetSysTable_ByItemCodeRt pRt, ref string pMsg) {
            WebApiInfo _info = new WebApiInfo();
            List<OP_GetSysTable_ByItemCodeResult> _rtnList = _info.OP_GetSysTable_ByItemCode(pRt, ref pMsg);
            return _rtnList;
        }




        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetValue_SetProcessSMSResult> OP_GetValue_SetProcessSMS(OP_GetValue_SetProcessSMSRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
            List<OP_GetValue_SetProcessSMSResult> _rtnList = _webApiInfo.OP_GetValue_SetProcessSMS(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetValue_GetOpUsr_ByKeyListResult> OP_GetValue_GetOpUsr_ByKeyList(OP_GetValue_GetOpUsr_ByKeyListRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
            List<OP_GetValue_GetOpUsr_ByKeyListResult> _rtnList = _webApiInfo.OP_GetValue_GetOpUsr_ByKeyList(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetValue_GetOperateSMSResult> OP_GetValue_GetOperateSMS(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            WebApiInfo _webApiInfo = new WebApiInfo();
            List<OP_GetValue_GetOperateSMSResult> _rtnList = _webApiInfo.OP_GetValue_GetOperateSMS(pRt, ref pMsg);
            return _rtnList;


        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetValue_GetSMSResult> OP_GetValue_GetSMS(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new WebApiInfo();
            List<OP_GetValue_GetSMSResult> wLst = _webApiInfo.OP_GetValue_GetSMS(pRt, ref pMsg);
            return wLst;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetValue_GenOperateDailySMSResult> OP_GetValue_GenOperateDailySMS(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new WebApiInfo();
            List<OP_GetValue_GenOperateDailySMSResult> wLst = _webApiInfo.OP_GetValue_GenOperateDailySMS(pRt, ref pMsg);
            return wLst;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetValue_GetOperateGameSiteLstResult> OP_GetValue_GetOperateGameSiteLst(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new WebApiInfo();
            List<OP_GetValue_GetOperateGameSiteLstResult> wLst = _webApiInfo.OP_GetValue_GetOperateGameSiteLst(pRt, ref pMsg);
            return wLst;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetRollTranDtlByOperateTranDtlRIDResult> OP_GetRollTranDtlByOperateTranDtlRID(GetRollTranDtlByOperateTranDtlRIDRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new WebApiInfo();
            List<OP_GetRollTranDtlByOperateTranDtlRIDResult> wLst = _webApiInfo.OP_GetRollTranDtlByOperateTranDtlRID(pRt, ref pMsg);
            return wLst;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public bool OP_CheckOperateSettleCutOff(OP_CheckOperateSettleCutOffRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new WebApiInfo();
            bool wReturn = _webApiInfo.OP_CheckOperateSettleCutOff(pRt, ref pMsg);
            return wReturn;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetValue_SetSMSDtlResult> OP_GetValue_SetSMSDtl(ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new WebApiInfo();
            List<OP_GetValue_SetSMSDtlResult> wLst = _webApiInfo.OP_GetValue_SetSMSDtl(ref pMsg);
            return wLst;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetValue_CurrRateResult> OP_GetValue_CurrRate(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new WebApiInfo();
            List<OP_GetValue_CurrRateResult> wLst = _webApiInfo.OP_GetValue_CurrRate(pRt, ref pMsg);
            return wLst;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public int OP_SetChangeAppsPassword(SetChangeAppsPasswordRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new WebApiInfo();
            return _webApiInfo.OP_SetChangeAppsPassword(pRt, ref pMsg);

        }


        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<Op_GetValue_GetOperateTranDtl_PLACEResult> Op_GetValue_GetOperateTranDtl_PLACE(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new WebApiInfo();
            List<Op_GetValue_GetOperateTranDtl_PLACEResult> wLst = _webApiInfo.Op_GetValue_GetOperateTranDtl_PLACE(pRt, ref pMsg);
            return wLst;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetAllShiftUserResult> OP_GetAllShiftUser(OP_GetAllShiftUserRt pRt, ref string pMsg) {
            // OP#2323 增加參數@pCompNo 20170324
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new WebApiInfo();
            List<OP_GetAllShiftUserResult> wLst = _webApiInfo.OP_GetAllShiftUser(pRt, ref pMsg);
            return wLst;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetShiftUser_OperateFollowResult> OP_GetShiftUser_OperateFollow(OP_GetShiftUser_OperateFollowRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new WebApiInfo();
            List<OP_GetShiftUser_OperateFollowResult> wLst = _webApiInfo.OP_GetShiftUser_OperateFollow(pRt, ref pMsg);
            return wLst;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_SetDocumentResult> OP_SetDocument(OP_SetDocumentRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new WebApiInfo();
            List<OP_SetDocumentResult> wLst = _webApiInfo.OP_SetDocument(pRt, ref pMsg);
            return wLst;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetValue_GetOperateLocationGrpLstResult> OP_GetValue_GetOperateLocationGrpLst(OP_GetValue_GetOperateLocationGrpLstRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new WebApiInfo();
            List<OP_GetValue_GetOperateLocationGrpLstResult> wLst = _webApiInfo.OP_GetValue_GetOperateLocationGrpLst(pRt, ref pMsg);
            return wLst;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetValue_GetOperateLocationGrpDtlResult> OP_GetValue_GetOperateLocationGrpDtl(List<OperateLocationMappingModel> pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new WebApiInfo();
            List<OP_GetValue_GetOperateLocationGrpDtlResult> wLst = _webApiInfo.OP_GetValue_GetOperateLocationGrpDtl(pRt, ref pMsg);
            return wLst;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public int OP_SetOperateLocationGrp(OP_SetOperateLocationGrpRt pRt, ref string pGameSiteCode, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new WebApiInfo();
            int _rtn = _webApiInfo.OP_SetOperateLocationGrp(pRt, ref pGameSiteCode, ref pMsg);
            return _rtn;
        }


        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetOperateGameSiteLstResult> OP_GetOperateGameSiteLst(ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new WebApiInfo();
            List<OP_GetOperateGameSiteLstResult> wLst = _webApiInfo.OP_GetOperateGameSiteLst(ref pMsg);
            return wLst;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetValue_GetOperateTranStaffResult> OP_GetValue_GetOperateTranStaff(OP_GetValue_GetOperateTranStaffRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new WebApiInfo();
            List<OP_GetValue_GetOperateTranStaffResult> wLst = _webApiInfo.OP_GetValue_GetOperateTranStaff(pRt, ref pMsg);
            return wLst;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public bool OP_CheckCompanyCompNo(OP_CheckCompanyCompNoRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new WebApiInfo();
            return _webApiInfo.OP_CheckCompanyCompNo(pRt, ref pMsg);

        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_CheckBeforeSetCustomerResult> OP_CheckBeforeSetCustomer(OP_CheckBeforeSetCustomerRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new WebApiInfo();
            List<OP_CheckBeforeSetCustomerResult> wLst = _webApiInfo.OP_CheckBeforeSetCustomer(pRt, ref pMsg);
            return wLst;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public int OP_SetCustomer(OP_SetCustomerRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new WebApiInfo();
            return _webApiInfo.OP_SetCustomer(pRt, ref pMsg);

        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetValue_SetCustomerResult> OP_GetValue_SetCustomer(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new WebApiInfo();
            return _webApiInfo.OP_GetValue_SetCustomer(pRt, ref pMsg);

        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public int OP_SetExt_EOPTranDtlSection(OP_SetExt_EOPTranDtlSectionRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
            int _rtn = _webApiInfo.OP_SetExt_EOPTranDtlSection(pRt, ref pMsg);
            return _rtn;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetValue_GetSMSOperateTableHisResult> OP_GetValue_GetSMSOperateTableHis(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
            List<OP_GetValue_GetSMSOperateTableHisResult> _rtnList = _webApiInfo.OP_GetValue_GetSMSOperateTableHis(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetOpsSettlePeriod_ByDateTimeResult> OP_GetOpsSettlePeriod_ByDateTime(DateTime pDateTime, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
            List<OP_GetOpsSettlePeriod_ByDateTimeResult> _rtnList = _webApiInfo.OP_GetOpsSettlePeriod_ByDateTime(pDateTime, ref pMsg);
            return _rtnList;

        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetValue_GetOpFollowShiftLstResult> OP_GetValue_GetOpFollowShiftLst(OP_GetValue_GetOpFollowShiftLstRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
            List<OP_GetValue_GetOpFollowShiftLstResult> _rtnList = _webApiInfo.OP_GetValue_GetOpFollowShiftLst(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetUsrListForOperateResult> OP_GetUsrListForOperate(OP_GetUsrListForOperateRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
            List<OP_GetUsrListForOperateResult> _rtnList = _webApiInfo.OP_GetUsrListForOperate(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetValue_GetOperateTranFollowAllMovementsByRefNoResult> OP_GetValue_GetOperateTranFollowAllMovementsByRefNo(OP_GetValue_GetOperateTranFollowAllMovementsByRefNoRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
            List<OP_GetValue_GetOperateTranFollowAllMovementsByRefNoResult> _rtnList = _webApiInfo.OP_GetValue_GetOperateTranFollowAllMovementsByRefNo(pRt, ref pMsg);
            return _rtnList;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<OP_GetValue_GetMOpFollowShiftLstResult> OP_GetValue_GetMOpFollowShiftLst(OP_GetValue_GetMOpFollowShiftLstRt pRt, ref string pMsg) {
            Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
            List<OP_GetValue_GetMOpFollowShiftLstResult> _rtnList = _webApiInfo.OP_GetValue_GetMOpFollowShiftLst(pRt, ref pMsg);
            return _rtnList;
        }
    }
}
