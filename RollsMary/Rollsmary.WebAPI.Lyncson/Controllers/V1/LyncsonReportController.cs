using Newtonsoft.Json;
using Rollsmary.WebAPI.Lyncson.Models;
using System;
using System.Collections.Generic;
using System.Net;
using System.Net.Http;
using System.Web.Http;
using Rollsmary.WebAPI.Lyncson.DataContext;
using RollsMary.WebAPI.Lyncson.Service;
using Rollsmary.WebAPI.Lyncson.Services;
using RollsMary.WebAPI.Lyncson.RequestModels;

namespace Rollsmary.WebAPI.Lyncson.Controllers.V1 {
    public class LyncsonReportController : ApiController {
        // GET api/values

        WebApiInfo __WebApiInfo = new WebApiInfo();
        //RollsMary.Data.Infos.Agent.AgentInfo __Agentinfo = new RollsMary.Data.Infos.Agent.AgentInfo();
        
        //public string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;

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

                List<GetLyncsonReportResult> _rtnLyncsonReport = __WebApiInfo.GetLyncsonReport(pRtLyncsonReportRt, ref pMsg);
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

                GetDocumentResult docResult = new GetDocumentResult() {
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

                SetDocumentRt pSetDocumentRt = new SetDocumentRt() {
                    pByteFile = Convert.FromBase64String(pRt.wfile),
                    bActionType = 'I'
                };

                pSetDocumentRt.pDocumentModel = new List<GetDocumentResult>();
                pSetDocumentRt.pDocumentModel.Add(docResult);

                var _rtn = __WebApiInfo.SetDocument(pSetDocumentRt, ref pErrCode, ref pMsg);

                if (pMsg == "OK") {
                    //Update [eLyncsonReport] table entry status to C
                    _rtnLyncsonReport[0].wStatus = 'C';
                    _rtnLyncsonReport[0].wDocumentRID = _rtn[0].RowID ?? 0;
                    SetLyncsonReportRt pRtSetLyncsonReportRt = new SetLyncsonReportRt();
                    pRtSetLyncsonReportRt.bActionType = 'U';
                    pRtSetLyncsonReportRt.pLst = _rtnLyncsonReport;
                    List<SetLyncsonReportResult> _rtnSetLyncsonReport = __WebApiInfo.SetLyncsonReport(pRtSetLyncsonReportRt, ref pErrCode, ref pMsg);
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

    }
}
