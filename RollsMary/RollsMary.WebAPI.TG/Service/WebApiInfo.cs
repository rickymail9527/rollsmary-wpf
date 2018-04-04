using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.WebAPI.TG.DataContext;
using RollsMary.WebAPI.TG.Models;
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

namespace RollsMary.WebAPI.TG.Service
{
    public partial class WebApiInfo {
        public WebApiInfo() {
           // InitSysInfo.Instance.Init();
        }

        private string connectionString = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        private string connectionString_rpt = ConfigurationManager.ConnectionStrings["RollsMaryRptConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        private string CRMConnectionString = ConfigurationManager.ConnectionStrings["CRMConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["CRMConnectionString"].ConnectionString;
        private string connectionString_api = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;
        
        public List<GetAgentByCodeInResult> GetAgentByCodeIn(string pAgentCodeIn)
        {
            List<GetAgentByCodeInResult> _rtn = new List<GetAgentByCodeInResult>();
            try
            {
                using (TGDataContext _dc = new TGDataContext(connectionString_api))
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
        
        //#region WebAPI.TG
        //// Travel Global (TG) 1.1
        public List<TG_GetAgentBalResult> TG_GetAgentBal(TG_GetAgentBalRt pRt, ref string pMsg)
        {
            List<TG_GetAgentBalResult> _rtn = new List<TG_GetAgentBalResult>();
            try
            {
                using (TGDataContext _dc = new TGDataContext(connectionString_api))
                {
                    _rtn = _dc.TG_GetAgentBal(pRt.AgentId).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("TG_GetAgentBal", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        // Travel Global (TG) - 1.2 Get Request ID Remain Time
        public TG_GetRequestIDRemainTimeResult TG_GetRequestIDRemainTime(TG_GetRequestIDRemainTimeRt pRt, ref int? pCode, ref string pMsg)
        {
            TG_GetRequestIDRemainTimeResult _rtn = new TG_GetRequestIDRemainTimeResult();
            try
            {
                using (TGDataContext _dc = new TGDataContext(connectionString_api))
                {
                    _rtn = _dc.TG_GetRequestIDRemainTime(pRt.RequestId, ref pCode, ref pMsg).FirstOrDefault();
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("TG_GetRequestIDRemainTime", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }




    }
}
