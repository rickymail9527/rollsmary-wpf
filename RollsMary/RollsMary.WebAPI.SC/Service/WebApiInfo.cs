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
using RollsMary.WebAPI.SC.DataContext;
using RollsMary.WebAPI.SC.Models.RequestModel;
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


namespace RollsMary.WebAPI.SC.Service
{
    public partial class WebApiInfo {
        public WebApiInfo() {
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
            using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString))
            {
                _dc.WriteApiLog(pCompNo, pApiName, pQueryStr, pPostData, pTranType, pSrc, pResponse, 0, pReferRID, pStatus, pActionDt, pType, ref _errCode, ref _errMessage);
            }
        }
        
        public List<GetAgentByCodeInResult> GetAgentByCodeIn(string pAgentCodeIn)
        {
            List<GetAgentByCodeInResult> _rtn = new List<GetAgentByCodeInResult>();
            try
            {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString_api))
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

        public List<OP_GetSysTable_ByItemCodeResult> OP_GetSysTable_ByItemCode(OP_GetSysTable_ByItemCodeRt pRt, ref string pMsg)
        {
            List<OP_GetSysTable_ByItemCodeResult> _rtnList = null;
            try
            {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.OP_GetSysTable_ByItemCode(pRt.pItemCode).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetSysTable_ByItemCode", _ex);
                throw new Exception(_ex.Message);
            }
        }

     
        public void SetPushData_APICall(UpdateStatusModel pModel, SC_GetTelRequestResult pTelRequest, string pMessage = "")
        {
            using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString))
            {
                SetPushData(pModel, pTelRequest, _dc, pMessage);
            }
        }

        private void SetPushData(UpdateStatusModel pModel, SC_GetTelRequestResult pTelRequest, ApiSCDataContext pDc, string pMessage = "")
        {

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
        




        public List<CISCO_GetLookUpLangResult> CISCO_GetLookUpLang(string pType, string pCode, string pLang)
        {
            List<CISCO_GetLookUpLangResult> _rtnList = new List<CISCO_GetLookUpLangResult>();

            try
            {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString))
                {
                    _rtnList = _dc.CISCO_GetLookUpLang(pType, pCode, pLang).ToList();

                    return _rtnList;
                }
            }
            catch (Exception _ex)
            {
                AcsUtils.WriteEvtLog("CISCO_GetLookUpLang", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSysTable_ByItemCodeResult> GetSysTable_ByItemCode(GetSysTable_ByItemCodeRt pRt, ref string pMsg)
        {
            List<GetSysTable_ByItemCodeResult> _rtnList = null;
            try
            {
                using (ApiSCDataContext _dc = new ApiSCDataContext(connectionString))
                {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSysTable_ByItemCode(pRt.pItemCode).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSysTable_ByItemCode", _ex);
                throw new Exception(_ex.Message);
            }
        }


    }
}
