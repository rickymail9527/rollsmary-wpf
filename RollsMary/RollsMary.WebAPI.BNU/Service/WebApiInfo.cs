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
using RollsMary.WebAPI.BNU.DataContext;
using RollsMary.WebAPI.BNU.Models.RequestModel;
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


namespace RollsMary.WebAPI.BNU.Service
{
    public partial class BNUWebApiInfo {
        public BNUWebApiInfo() {
           // InitSysInfo.Instance.Init();
        }

        private string connectionString = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        private string connectionString_rpt = ConfigurationManager.ConnectionStrings["RollsMaryRptConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        private string CRMConnectionString = ConfigurationManager.ConnectionStrings["CRMConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["CRMConnectionString"].ConnectionString;
        private string connectionString_api = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;

        public List<SetAgentCardApplicationResult> SetAgentCardApplication(SetAgentCardApplicationRt pRt, ref int? pErrCode, ref string pMsg)
        {
            try
            {
                List<SetAgentCardApplicationResult> _lst = new List<SetAgentCardApplicationResult>();
                using (BNUDataContext _dc = new BNUDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentCardApplication_ByRowIDResult>(pRt.pAgentCardApplicationData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _lst = _dc.SetAgentCardApplication(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }

                // pMsg = (pMsg == "" ? "OK" : pMsg);
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }

                return _lst;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentCardApplication", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentCard_ByCardCodeInResult> GetAgentCard_ByCardCodeIn(string pCardCodeIn, string pAgentCodeIn = "")
        {
            List<GetAgentCard_ByCardCodeInResult> _rtn = new List<GetAgentCard_ByCardCodeInResult>();
            try
            {
                using (BNUDataContext _dc = new BNUDataContext(connectionString_api))
                {
                    _rtn = _dc.GetAgentCard_ByCardCodeIn(pCardCodeIn, pAgentCodeIn).ToList();
                }
            }
            catch (Exception _ex)
            {
                AcsUtils.WriteEvtLog("GetAgentCard_ByCardCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetAgentCardApplication_ByRowIDResult> GetAgentCardApplication_ByRowID(long RowId)
        {
            List<GetAgentCardApplication_ByRowIDResult> _rtn = new List<GetAgentCardApplication_ByRowIDResult>();
            try
            {
                using (BNUDataContext _dc = new BNUDataContext(connectionString_api))
                {
                    _rtn = _dc.GetAgentCardApplication_ByRowID(RowId).ToList();
                }
            }
            catch (Exception _ex)
            {
                AcsUtils.WriteEvtLog("GetAgentCardApplication_ByRowID", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<SetAgentCardResult> SetAgentCard_BNU(SetAgentCard_BNURt pRt, ref int? pErrCode, ref string pMsg)
        {
            try
            {
                List<SetAgentCardResult> _lst = new List<SetAgentCardResult>();
                using (BNUDataContext _dc = new BNUDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentCard_ByCardCodeInResult>(pRt.wLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _lst = _dc.SetAgentCard(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }

                // pMsg = (pMsg == "" ? "OK" : pMsg);
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }

                return _lst;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentCard_BNU", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentCardApplication_ByCardCodeInResult> GetAgentCardApplication_ByCardCodeIn(string pCardCodeIn, char pApplicationType, char pStatus)
        {
            List<GetAgentCardApplication_ByCardCodeInResult> _rtn = new List<GetAgentCardApplication_ByCardCodeInResult>();
            try
            {
                using (BNUDataContext _dc = new BNUDataContext(connectionString_api))
                {
                    _rtn = _dc.GetAgentCardApplication_ByCardCodeIn(pCardCodeIn, pApplicationType, pStatus).ToList();
                }
            }
            catch (Exception _ex)
            {
                AcsUtils.WriteEvtLog("GetAgentCardApplication_ByCardCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<BNU_SetExpTranResult> BNU_SetExpTran(BNU_SetExpRt pRt, ref long? pRowID, ref int? pErrCode, ref string pErrMsg)
        {
            List<BNU_SetExpTranResult> _rtnList = new List<BNU_SetExpTranResult>();
            try
            {
                using (BNUDataContext _dc = new BNUDataContext(connectionString))
                {
                    _rtnList = _dc.BNU_SetExpTran(pRt.acsId, pRt.btmSysId, pRt.compNo, pRt.agentCodeIn, pRt.custName, pRt.expDatetime, pRt.invoiceDatetime, pRt.currency,
                                    pRt.paymentMethod, pRt.expAmount, pRt.refAmount, pRt.referenceNo, pRt.memberNo, pRt.extUpdBy, pRt.remark,
                                    ref pRowID, ref pErrCode, ref pErrMsg).ToList();
                }
            }
            catch (Exception _ex)
            {
                pErrMsg = _ex.Message;
                AcsUtils.WriteEvtLog("BNU_SetExpTran", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        
    }
}
