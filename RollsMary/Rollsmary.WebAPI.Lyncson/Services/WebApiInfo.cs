using AcsFabric.Data.Helper;
using Rollsmary.WebAPI.Lyncson.DataContext;
using RollsMary.WebAPI.Lyncson.RequestModels;
using RollsMary.WebAPI.Lyncson.Service;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Web;
using System.Xml.Linq;

namespace Rollsmary.WebAPI.Lyncson.Services {
    public class WebApiInfo {

        private string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;

        public List<SetDocumentResult> SetDocument(SetDocumentRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetDocumentResult> _rtnLst = null;
        
            var _guid = string.IsNullOrEmpty(pRt.pDocumentModel.Select(s => s.wGuid).FirstOrDefault()) ?
                RollsMary.Share.Global.Func.GenGuid("DOC") :
                pRt.pDocumentModel.Select(s => s.wGuid).FirstOrDefault();
            pRt.pDocumentModel.ForEach(m => m.wGuid = _guid);
            try {
                using (ApiLyncsonDataContext _dc = new ApiLyncsonDataContext(__cs)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetDocumentResult>(pRt.pDocumentModel).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

             
                    _rtnLst = _dc.SetDocument(pXML, pRt.bActionType, pRt.bMainCompNo, new System.Data.Linq.Binary(pRt.pByteFile), 'N', pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                  

                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }

                }

                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetDocument", _ex);
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }



        public List<GetLyncsonReportResult> GetLyncsonReport(GetLyncsonReportRt pRt, ref string pMsg) {
            List<GetLyncsonReportResult> _rtnList = null;
            try {
                using (ApiLyncsonDataContext _dc = new ApiLyncsonDataContext(__cs)) {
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
                using (ApiLyncsonDataContext _dc = new ApiLyncsonDataContext(__cs)) {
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