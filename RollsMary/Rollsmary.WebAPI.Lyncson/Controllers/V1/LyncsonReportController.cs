using Newtonsoft.Json;
using Rollsmary.WebAPI.Lyncson.Models;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;
using System.Web;
using System.Web.Http;
using RollsMary.Data.RequestModels.Base;
using RollsMary.Base.BaseService;
using RollsMary.Data.DataContext.CreditControlContext;
using System.Configuration;
using RollsMary.Data.RequestModels.CreditControl;
using RollsMary.Data;
using System.Xml.Linq;
using AcsFabric.Data.Helper;

namespace Rollsmary.WebAPI.Lyncson.Controllers.V1 {
    public class LyncsonReportController : ApiController {
        // GET api/values
        
        RollsMary.Data.Infos.Base.BaseInfo __Baseinfo = new RollsMary.Data.Infos.Base.BaseInfo();
        RollsMary.Data.Infos.Agent.AgentInfo __Agentinfo = new RollsMary.Data.Infos.Agent.AgentInfo();
        
        public string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;

        [HttpPost]
        public HttpResponseMessage TestFunction([FromBody] LyncsonReportUploadRt pRt) {
            LyncsonReportUploadRp pRp = new LyncsonReportUploadRp();
            pRp.wRowID = pRt.wRowID;
            pRp.wReportID = pRt.wReportID;
            return Request.CreateErrorResponse(HttpStatusCode.OK, JsonConvert.SerializeObject(pRp));
        }

        [HttpPost]
        public HttpResponseMessage UploadReport([FromBody] LyncsonReportUploadRt pRt) {
            LyncsonReportUploadRp pRp = new LyncsonReportUploadRp();
            pRp.wRowID = pRt.wRowID;
            pRp.wReportID = pRt.wReportID;

            try {
                
               
                int? pErrCode = 0;
                string pMsg = "";
                // Validation. Check entry exists
                GetLyncsonReportRt pRtLyncsonReportRt = new GetLyncsonReportRt();
                pRtLyncsonReportRt.pRowID = pRt.wRowID;

                List<GetLyncsonReportResult> _rtnLyncsonReport = GetLyncsonReport(pRtLyncsonReportRt, ref pMsg);
                if (_rtnLyncsonReport.Count == 0) {
                    pRp.wMsg = "Report ID does not exist.";
                    pRp.wMsgCode = -1;
                    return Request.CreateErrorResponse(HttpStatusCode.OK, JsonConvert.SerializeObject(pRp));
                } else if (_rtnLyncsonReport[0].wStatus == 'C') {
                    pRp.wMsg = "This report have been uploaded.";
                    pRp.wMsgCode = -1;
                    return Request.CreateErrorResponse(HttpStatusCode.OK, JsonConvert.SerializeObject(pRp));
                }
                // Validation. Check entry exists

                RollsMary.Data.DataContext.BaseContext.GetDocumentResult docResult = new RollsMary.Data.DataContext.BaseContext.GetDocumentResult() {
                    wStatus = 'A',
                    wUpdDt = DateTime.UtcNow.AddHours(8),
                    wUpdBy = 0,
                    wType = "DOC",
                    wRefTable = "eLyncsonReport",
                    wRefRID = pRt.wRowID,
                    wDocName = pRt.wDocName,
                    wDocExt = "pdf",
                    wSizeType = 'O',
                    wCategory = "LYNCSON_REPORT",
                    wCompNo = 0,
                    wCageCodeIn = ""
                };

                RollsMary.Data.RequestModels.Base.SetDocumentRt pSetDocumentRt = new RollsMary.Data.RequestModels.Base.SetDocumentRt() {
                    pByteFile = Convert.FromBase64String(pRt.wfile),
                    bActionType = 'I'
                };

                pSetDocumentRt.pDocumentModel = new List<RollsMary.Data.DataContext.BaseContext.GetDocumentResult>();
                pSetDocumentRt.pDocumentModel.Add(docResult);

                var _rtn = __Baseinfo.SetDocument(pSetDocumentRt, ref pErrCode, ref pMsg);

                if (pMsg == "OK") {
                    //Update  [eLyncsonReport] table entry status to C
                    _rtnLyncsonReport[0].wStatus = 'C';
                    _rtnLyncsonReport[0].wDocumentRID = _rtn[0].RowID ?? 0;
                    SetLyncsonReportRt pRtSetLyncsonReportRt = new SetLyncsonReportRt();
                    pRtSetLyncsonReportRt.bActionType = 'U';
                    pRtSetLyncsonReportRt.pLst = _rtnLyncsonReport;
                    List<SetLyncsonReportResult> _rtnSetLyncsonReport = SetLyncsonReport(pRtSetLyncsonReportRt, ref pErrCode, ref pMsg);
                }

                if (pMsg == "OK") {
                    pRp.wMsg = "Report upload successfully";
                    pRp.wMsgCode = 1;
                }
                return Request.CreateErrorResponse(HttpStatusCode.OK, JsonConvert.SerializeObject(pRp));
            }
            catch (Exception _ex) {
                AcsUtils.WriteEvtLog("UploadReport", _ex);
                pRp.wMsg = _ex.Message;
                pRp.wMsgCode = -1;
                return Request.CreateErrorResponse(HttpStatusCode.InternalServerError, JsonConvert.SerializeObject(pRp));
            }
            
      
        }

        public List<GetLyncsonReportResult> GetLyncsonReport(GetLyncsonReportRt pRt, ref string pMsg) {
            List<GetLyncsonReportResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(__cs)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetLyncsonReport(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetLyncsonReport", _ex);
                throw;
            }
        }

        public List<SetLyncsonReportResult> SetLyncsonReport(SetLyncsonReportRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetLyncsonReportResult> _rtnLst = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(__cs)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    long? _returnRID = 0;
                    string _pXMLStr = Transform.ToXML<GetLyncsonReportResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetLyncsonReport(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, 'N', ref _returnRID, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetLyncsonReport", _ex);
                throw new Exception(_ex.Message);
            }
        }
    }
}
