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
using RollsMary.WebAPI.EMI.DataContext;
using RollsMary.WebAPI.EMI.Models;

namespace RollsMary.WebAPI.EMI.Service
{
    public partial class EmiWebApiInfo {
        public EmiWebApiInfo() {
           // InitSysInfo.Instance.Init();
        }

        private string connectionString = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        private string connectionString_rpt = ConfigurationManager.ConnectionStrings["RollsMaryRptConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        private string CRMConnectionString = ConfigurationManager.ConnectionStrings["CRMConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["CRMConnectionString"].ConnectionString;
        private string connectionString_api = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;

        

        private void WriteApiLog(int pCompNo, string pApiName, string pQueryStr, string pPostData, string pTranType, string pSrc, string pResponse, Int64? pReferRID, string pStatus = "O", DateTime? pActionDt = null, string pType = "")
        {
            int? _errCode = 0;
            string _errMessage = "";
            using (EMIDBDataContext _dc = new EMIDBDataContext(connectionString))
            {
                _dc.WriteApiLog(pCompNo, pApiName, pQueryStr, pPostData, pTranType, pSrc, pResponse, 0, pReferRID, pStatus, pActionDt, pType, ref _errCode, ref _errMessage);
            }
        }
        
        //#region WebAPI.EMI
        // EMI
        public EMI_GetAvailableBalByCardNoResult EMI_GetAvailableBalByCardNo(EMI_GetAvailableBalRt pRt, ref string pMsg)
        {
            EMI_GetAvailableBalByCardNoResult _rtn = new EMI_GetAvailableBalByCardNoResult();
            try
            {
                using (EMIDBDataContext _dc = new EMIDBDataContext(connectionString_api))
                {
                    _rtn = _dc.EMI_GetAvailableBalByCardNo(pRt.pCardNo).FirstOrDefault();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("EMI_GetAvailableBalByCardNo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public EMI_SetUsrChipTranWithdrawResult EMI_SetUsrChipTranWithdraw(EMI_SetUsrChipTranWithdrawRt pRt, ref int? _errCode, ref string pMsg)
        {
            EMI_SetUsrChipTranWithdrawResult _rtn = new EMI_SetUsrChipTranWithdrawResult();
            var _tmp = new List<EMI_SetUsrChipTranWithdrawRt>();
            _tmp.Add(pRt);

            try
            {
                using (EMIDBDataContext _dc = new EMIDBDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<EMI_SetUsrChipTranWithdrawRt>(_tmp).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtn = _dc.EMI_SetUsrChipTranWithdraw(pXML, pRt.pTxToken, ref _errCode, ref pMsg).FirstOrDefault();
                }
                var _json = JsonConvert.SerializeObject(pRt);
                WriteApiLog(95, "EMI/V1/PerformExpense", _json, "", "I", "EMI", string.Concat("ErrorCode : ", _errCode, " Msg : ", pMsg), 0, "C");
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("EMI_SetUsrChipTranWithdraw", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public EMI_SetUsrChipRollBackResult EMI_SetUsrChipRollBack(EMI_SetUsrChipRollBackRt pRt, ref string pMsg)
        {
            EMI_SetUsrChipRollBackResult _rtn = new EMI_SetUsrChipRollBackResult();
            int? _errCode = 0;
            try
            {
                using (EMIDBDataContext _dc = new EMIDBDataContext(connectionString_api))
                {
                    _rtn = _dc.EMI_SetUsrChipRollBack(pRt.pTxToken, ref _errCode, ref pMsg).FirstOrDefault();
                }
                var _json = JsonConvert.SerializeObject(pRt);
                WriteApiLog(95, "EMI/V1/ReverseExpense", _json, "", "I", "EMI", string.Concat("ErrorCode : ", _errCode, " Msg : ", pMsg), 0, "C");
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("EMI_SetUsrChipRollBack", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        
    }
}
