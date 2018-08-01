using AcsFabric.Data.Helper;
using Newtonsoft.Json;
//using RollsMary.Data.RequestModels.WebApi;
//using RollsMary.Data.Helpers;
//using RollsMary.Data.DataContext.WebApiContext;
//using RollsMary.Data.Helpers;
//using RollsMary.Data.RequestModels.WebApi;
//using RollsMary.Data.WS_CRM;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
//using RollsMary.WebAPI.BNU.DataContext;
//using RollsMary.WebAPI.BNU.Models.RequestModel;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.IO;
using System.Linq;
using System.Net;
using System.Text;
using System.Text.RegularExpressions;
using System.Xml;
using System.Xml.Linq;
using RollsMary.WebAPI.CRMDB.DataContext;
using RollsMary.WebAPI.CRMDB.Models;

namespace RollsMary.WebAPI.CRMDB.Service
{
    public partial class CrmDBWebApiInfo {
        public CrmDBWebApiInfo() {
           // InitSysInfo.Instance.Init();
        }

        private string connectionString = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        private string connectionString_rpt = ConfigurationManager.ConnectionStrings["RollsMaryRptConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        private string CRMConnectionString = ConfigurationManager.ConnectionStrings["CRMConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["CRMConnectionString"].ConnectionString;
        private string connectionString_api = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;
  
        // CRM Dashboard (CRMDB)
        public List<CRMDB_GetAgentInfoResult> CRMDB_GetAgentInfo(CRMDB_GetAgentInfoRt pRt, ref string pMsg)
        {
            List<CRMDB_GetAgentInfoResult> _rtn = new List<CRMDB_GetAgentInfoResult>();
            try
            {
                using (CRMDBDataContext _dc = new CRMDBDataContext(connectionString_api))
                {
                    _rtn = _dc.CRMDB_GetAgentInfo(pRt.AgentCodeIn).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRMDB_GetAgentInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }


        public List<CRMDB_GetAgentRelatedAccountResult> CRMDB_GetAgentRelatedAccount(CRMDB_GetAgentRelatedAccountRt pRt, ref string pMsg)
        {
            List<CRMDB_GetAgentRelatedAccountResult> _rtn = new List<CRMDB_GetAgentRelatedAccountResult>();
            try
            {
                using (CRMDBDataContext _dc = new CRMDBDataContext(connectionString_api))
                {
                    _rtn = _dc.CRMDB_GetAgentRelatedAccount(pRt.AgentCodeIn).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRMDB_GetAgentRelatedAccount", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<CRMDB_GetAgentTreeViewResult> CRMDB_GetAgentTreeView(CRMDB_GetAgentTreeViewRt pRt, ref string pMsg)
        {
            List<CRMDB_GetAgentTreeViewResult> _rtn = new List<CRMDB_GetAgentTreeViewResult>();
            try
            {
                using (CRMDBDataContext _dc = new CRMDBDataContext(connectionString_api))
                {
                    _rtn = _dc.CRMDB_GetAgentTreeView(pRt.AgentCodeIn).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRMDB_GetAgentTreeView", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<CRMDB_GetAgentHSCheckInResult> CRMDB_GetAgentHSCheckIn(CRMDB_GetAgentHSCheckInRt pRt, ref string pMsg)
        {
            List<CRMDB_GetAgentHSCheckInResult> _rtn = new List<CRMDB_GetAgentHSCheckInResult>();
            try
            {
                using (CRMDBDataContext _dc = new CRMDBDataContext(connectionString_api))
                {
                    _rtn = _dc.CRMDB_GetAgentHSCheckIn(pRt.AgentCodeIn, pRt.Period, pRt.NumberOfMonths, pRt.CompNo).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRMDB_GetAgentHSCheckIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<CRMDB_GetAgentHSRollingResult> CRMDB_GetAgentHSRolling(CRMDB_GetAgentHSRollingRt pRt, ref string pMsg)
        {
            List<CRMDB_GetAgentHSRollingResult> _rtn = new List<CRMDB_GetAgentHSRollingResult>();
            try
            {
                using (CRMDBDataContext _dc = new CRMDBDataContext(connectionString_api))
                {
                    _rtn = _dc.CRMDB_GetAgentHSRolling(pRt.AgentCodeIn, pRt.Period, pRt.NumberOfMonths).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRMDB_GetAgentHSRolling", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<CRMDB_GetAgentHSExpenseResult> CRMDB_GetAgentHSExpense(CRMDB_GetAgentHSExpenseRt pRt, ref string pMsg)
        {
            List<CRMDB_GetAgentHSExpenseResult> _rtn = new List<CRMDB_GetAgentHSExpenseResult>();
            try
            {
                using (CRMDBDataContext _dc = new CRMDBDataContext(connectionString_api))
                {
                    _rtn = _dc.CRMDB_GetAgentHSExpense(pRt.AgentCodeIn, pRt.Period, pRt.NumberOfMonths).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRMDB_GetAgentHSExpense", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<CRMDB_GetAgentHSWinLossResult> CRMDB_GetAgentHSWinLoss(CRMDB_GetAgentHSWinLossRt pRt, ref string pMsg)
        {
            List<CRMDB_GetAgentHSWinLossResult> _rtn = new List<CRMDB_GetAgentHSWinLossResult>();
            try
            {
                using (CRMDBDataContext _dc = new CRMDBDataContext(connectionString_api))
                {
                    _rtn = _dc.CRMDB_GetAgentHSWinLoss(pRt.AgentCodeIn).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRMDB_GetAgentHSWinLoss", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<CRMDB_GetAgentHSCreditResult> CRMDB_GetAgentHSCredit(CRMDB_GetAgentHSCreditRt pRt, ref string pMsg)
        {
            List<CRMDB_GetAgentHSCreditResult> _rtn = new List<CRMDB_GetAgentHSCreditResult>();
            try
            {
                using (CRMDBDataContext _dc = new CRMDBDataContext(connectionString_api))
                {
                    _rtn = _dc.CRMDB_GetAgentHSCredit(pRt.AgentCodeIn).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRMDB_GetAgentHSCredit", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }


        public List<CRMDB_GetAgentInHouseSummaryResult> CRMDB_GetAgentInHouseSummary(CRMDB_GetAgentInHouseSummaryRt pRt, ref string pMsg)
        {
            List<CRMDB_GetAgentInHouseSummaryResult> _rtn = new List<CRMDB_GetAgentInHouseSummaryResult>();
            try
            {
                using (CRMDBDataContext _dc = new CRMDBDataContext(connectionString_api))
                {
                    _rtn = _dc.CRMDB_GetAgentInHouseSummary(pRt.AgentCodeIn, pRt.LastCheckInTran).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRMDB_GetAgentInHouseSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }


        public List<CRMDB_GetAgentLastTranResult> CRMDB_GetAgentLastTran(CRMDB_GetAgentLastTranRt pRt, ref string pMsg)
        {
            List<CRMDB_GetAgentLastTranResult> _rtn = new List<CRMDB_GetAgentLastTranResult>();
            try
            {
                using (CRMDBDataContext _dc = new CRMDBDataContext(connectionString_api))
                {
                    _rtn = _dc.CRMDB_GetAgentLastTran(pRt.AgentCodeIn).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRMDB_GetAgentLastTran", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }


        public List<CRMDB_GetAgentCheckInByCageResult> CRMDB_GetAgentCheckInByCage(CRMDB_GetAgentCheckInByCageRt pRt, ref string pMsg)
        {
            List<CRMDB_GetAgentCheckInByCageResult> _rtn = new List<CRMDB_GetAgentCheckInByCageResult>();
            try
            {
                using (CRMDBDataContext _dc = new CRMDBDataContext(connectionString_api))
                {
                    _rtn = _dc.CRMDB_GetAgentCheckInByCage(pRt.AgentCodeIn).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRMDB_GetAgentCheckInByCage", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }


        public List<CRMDB_GetAgentFollowResult> CRMDB_GetAgentFollow(CRMDB_GetAgentFollowRt pRt, ref string pMsg)
        {
            List<CRMDB_GetAgentFollowResult> _rtn = new List<CRMDB_GetAgentFollowResult>();
            try
            {
                using (CRMDBDataContext _dc = new CRMDBDataContext(connectionString_api))
                {
                    _rtn = _dc.CRMDB_GetAgentFollow(pRt.AgentCodeIn).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("CRMDB_GetAgentFollow", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        //#endregion





        // Customer External Rolling
        public List<SetProcessCustExternalRollResult> SetProcessCustExternalRoll(SetProcessCustExternalRollRt pRt, ref int? pErrCode, ref string pMsg, ref long? pCustomerRid, ref long? pCustExternalRollRid)
        {
            try
            {
                List<SetProcessCustExternalRollResult> _lst = new List<SetProcessCustExternalRollResult>();
                using (CRMDBDataContext _dc = new CRMDBDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<SetProcessCustExternalRollModel>(pRt.wLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _lst = _dc.SetProcessCustExternalRoll(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, ref pCustomerRid, ref pCustExternalRollRid).ToList();
                }
                //pMsg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                return _lst;
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetProcessCustExternalRoll", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetAgentByCodeInResult> GetAgentByCodeIn(string pAgentCodeIn)
        {
            List<GetAgentByCodeInResult> _rtn = new List<GetAgentByCodeInResult>();
            try
            {
                using (CRMDBDataContext _dc = new CRMDBDataContext(connectionString))
                {
                    _rtn = _dc.GetAgentByCodeIn(pAgentCodeIn).ToList();
                }
            }
            catch (Exception _ex)
            {
                AcsUtils.WriteEvtLog("GetAgentByCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }





    }
}
