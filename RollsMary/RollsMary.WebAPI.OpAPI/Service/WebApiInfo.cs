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
using RollsMary.WebAPI.OpAPI.Models;
using RollsMary.WebAPI.OpAPI.DataContext;
using AcsFabric.Data.Helper;

namespace RollsMary.WebAPI.OpAPI.Service
{
    public partial class ApiDBWebApiInfo {
        public ApiDBWebApiInfo() {
           // InitSysInfo.Instance.Init();
        }

        private string connectionString = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        private string connectionString_rpt = ConfigurationManager.ConnectionStrings["RollsMaryRptConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        private string CRMConnectionString = ConfigurationManager.ConnectionStrings["CRMConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["CRMConnectionString"].ConnectionString;
        private string connectionString_api = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;

        public List<GetAgentByCodeResult> GetAgentByCode(GetAgentByCodeRt pRt, ref string pMsg)
        {
            List<GetAgentByCodeResult> _rtnList = new List<GetAgentByCodeResult>();
            try
            {
                using (OpAPIDBDataContext _dc = new OpAPIDBDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentByCode(pRt.pAgentCode, pRt.pLineGrp).ToList();

                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentByCode", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        
        public List<OP_GetValue_SetCustomerResult> OP_GetValue_SetCustomer(OP_GetValue_ByTableCodeKeyListRt pRt, ref string pMsg)
        {
            List<OP_GetValue_SetCustomerResult> _rtnList = null;
            try
            {
                using (OpAPIDBDataContext _dc = new OpAPIDBDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(pRt.pOpTableKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.OP_GetValue_SetCustomer(_pXml).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetValue_SetCustomer", _ex);
                throw new Exception(_ex.Message);
            }
        }
        
        public List<WS_OPDB.OpCustBlackListModel> OPAPI_GetCustBlackList(WS_OPDB.GetCustBlackListRt pRt, ref string pMsg)
        {
            List<WS_OPDB.OpCustBlackListModel> _rtnLst = new List<WS_OPDB.OpCustBlackListModel>();
            try
            {
                string _agentCodeIn = pRt.pAgentCodeIn;
                string _agentCode = pRt.pAgentCode;
                if (string.IsNullOrEmpty(_agentCodeIn))
                {
                    GetAgentByCodeRt _getAgentByCodeRt = new GetAgentByCodeRt() { pAgentCode = _agentCode, pLineGrp = string.Empty };
                    List<GetAgentByCodeResult> _getAgentByCodeLst = GetAgentByCode(_getAgentByCodeRt, ref pMsg);
                    if (pMsg == "OK")
                    {
                        if (_getAgentByCodeLst != null && _getAgentByCodeLst.Count > 0)
                        {
                            pRt.pAgentCodeIn = _getAgentByCodeLst.Select(s => s.wAgentCodeIn).FirstOrDefault();
                        }
                        else
                        {
                            pMsg = Lang.txtxFailedTofind + "AgentCodeIn";
                        }
                    }
                }

                WS_OPDB.OperateDbSoapClient _client = new WS_OPDB.OperateDbSoapClient();
                _rtnLst = _client.GetCustBlackList(pRt, ref pMsg).ToList();

                if (_rtnLst != null && _rtnLst.Count > 0)
                {
                    WS_OPDB.OpCustBlackListModel _model = _rtnLst.FirstOrDefault();
                    if (_model.wCustLst != null && _model.wCustLst.Count() > 0)
                    {
                        List<WS_OPDB.OpCustBlackModel> _custLst = _model.wCustLst.ToList();
                        List<OpTableCodeKeyModel> _keyList = new List<OpTableCodeKeyModel>();
                        //mAgent
                        _keyList.AddRange((from o in _custLst
                                           group o by o.AgentCodeIn into g
                                           select new OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                                    );

                        OP_GetValue_ByTableCodeKeyListRt _rt = new OP_GetValue_ByTableCodeKeyListRt()
                        {
                            pOpTableKeyList = _keyList
                        };
                        List<OP_GetValue_SetCustomerResult> _modeLst = OP_GetValue_SetCustomer(_rt, ref pMsg).ToList();
                        if (_modeLst != null && _modeLst.Count > 0)
                        {
                            foreach (List<WS_OPDB.OpCustBlackModel> _custList in _rtnLst.Select(s => s.wCustLst.ToList()).ToList())
                            {
                                _custList.ForEach(g => g.AgentDisplay = _modeLst.Where(r => r.wTableName == "mAgent" && r.wKey == g.AgentCodeIn).Select(s => s.wValueSecond).FirstOrDefault());
                            }


                        }

                    }

                }
                else
                {
                    pMsg = Lang.txtxFailedTofind + Lang.global_txtCustomer;
                }
            }
            catch (Exception _ex)
            {

                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPAPI_GetCustBlackList", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnLst;
        }

        public List<WS_OPDB.OPAPI_GetOpsCustBlackList_BetTranResult> OPAPI_GetOpsCustBlackList_BetTran(WS_OPDB.OPAPI_GetOpsCustBlackList_BetTranRt pRt, ref string pMsg)
        {
            List<WS_OPDB.OPAPI_GetOpsCustBlackList_BetTranResult> _rtnLst = new List<WS_OPDB.OPAPI_GetOpsCustBlackList_BetTranResult>();
            try
            {
                WS_OPDB.OperateDbSoapClient _client = new WS_OPDB.OperateDbSoapClient();
                _rtnLst = _client.OPAPI_GetOpsCustBlackList_BetTran(pRt, ref pMsg).ToList();
            }
            catch (Exception _ex)
            {

                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPAPI_GetOpsCustBlackList_BetTran", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnLst;
        }
        
    }
}
