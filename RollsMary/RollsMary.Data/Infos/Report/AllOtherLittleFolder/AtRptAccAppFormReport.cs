using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Data.RequestModels.Report;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Data.Linq;
using System.IO;
using System.Linq;
using System.Windows.Media.Imaging;

namespace RollsMary.Data.Infos.Report {

    public class AtRptAccAppFormReport : BaseActiveReport, IActiveReport {
        private string _agentCodeIn = string.Empty;

        public AtRptAccAppFormReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            if (__valCollect["pAgentCodeIn"] is string)
                _agentCodeIn = __valCollect["pAgentCodeIn"].ToString();

            base.InitParam();
        }

        public AtRptAccAppFormReport(string pAgentCodeIn) {
            __valCollect = new NameValueCollection();
            _agentCodeIn = pAgentCodeIn;

            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            // RACCAPPFORM
            return GenAccAppForm('N');
        }

        public void SavePDFReport() {
            GenAccAppForm('Y');
        }

        private byte[] GenAccAppForm(char pWriteLog) {
            ReportInfo _info = new ReportInfo();
            try {
                // Check & get app Form in eDocument
                List<GetDocumentResult> _docList = _info.GetDocument(new GetDocumentByRowIDRt { pAgentCodeIn = _agentCodeIn, bPageNum = 1, bPageSize = 9999 });
                if (_docList.Count > 0) {
                    GetDocumentResult _doc = _docList.Where(s => s.wSysRemark == "開戶表").OrderByDescending(x => x.wUpdDt).FirstOrDefault();
                    if (_doc != null)
                        return _doc.wFileData.ToArray();
                }
                string _ONTELB = _info.GetSysTable_ByItemCode("ON_TELB").FirstOrDefault().wValue;
                // Gen new app Form by Data
                List<GetRptAccAppFormResult> _AccAppFormLst = _info.GetRptAccAppForm(_agentCodeIn).ToList();
                if (_AccAppFormLst.Count() > 0) {
                    AtRptAccAppForm rptAccAppForm = new AtRptAccAppForm();
                    Dictionary<string, BitmapImage> _imageLst = new Dictionary<string, BitmapImage>();

                    // Gat Agent SignID
                    List<GetDocumentByRowIDResult> _doc = _info.GetDocumentByRowID(new GetDocumentByRowIDRt() { pAgentCodeIn = _agentCodeIn, pRowID = _AccAppFormLst.FirstOrDefault().wSignRID ?? 0 });
                    if (_doc.Count() > 0) {
                        Binary bin = _doc.FirstOrDefault().wFileData;
                        List<byte[]> _BytePhoto = new System.Collections.Generic.List<byte[]>();
                        var _image = new BitmapImage();

                        if (bin.Length > 3) {
                            _BytePhoto.Add(bin.ToArray());

                            using (var _ms = new MemoryStream(_BytePhoto[0])) {
                                _image.BeginInit();
                                _image.CacheOption = BitmapCacheOption.OnLoad; // here
                                _image.StreamSource = _ms;
                                _image.EndInit();
                            }

                            _imageLst.Add(_agentCodeIn, _image);
                        }
                    }

                    // Get Auth Sign
                    foreach (GetRptAccAppFormResult _appFormData in _AccAppFormLst) {
                        _doc = _info.GetDocumentByRowID(new GetDocumentByRowIDRt() { pAgentCodeIn = _appFormData.wAgentCodeIn_Auth, pRowID = _appFormData.wSignRID_Auth ?? 0 });
                        if (_doc.Count() > 0) {
                            Binary bin = _doc.FirstOrDefault().wFileData;
                            List<byte[]> _BytePhoto = new System.Collections.Generic.List<byte[]>();
                            var _image = new BitmapImage();

                            if (bin.Length > 3) {
                                _BytePhoto.Add(bin.ToArray());

                                using (var _ms = new MemoryStream(_BytePhoto[0])) {
                                    _image.BeginInit();
                                    _image.CacheOption = BitmapCacheOption.OnLoad; // here
                                    _image.StreamSource = _ms;
                                    _image.EndInit();
                                }

                                _imageLst.Add(_appFormData.wAgentCodeIn_Auth, _image);
                            }
                        }
                    }

                    rptAccAppForm.DataSource = _AccAppFormLst;
                    rptAccAppForm.SetParam(_AccAppFormLst, _imageLst, _ONTELB);

                    rptAccAppForm.Run(false);
                    byte[] _pdf = ExportPDF(rptAccAppForm.Document);
                    UploadAccAppForm(_agentCodeIn, _pdf);
                    return _pdf;
                } else {
                    return PrintNotRecord();
                }
            } catch (Exception _ex) {
                _info.Add_ErrorLog(0, 0, "GenAppForm", "error" + _ex.Message);
                throw new Exception(_ex.Message);
            }
        }

        private void UploadAccAppForm(string pAgentCodeIn, byte[] pPDF) {
            ReportInfo _info = new ReportInfo();
            string _ONTELB = _info.GetSysTable_ByItemCode("ON_TELB").FirstOrDefault().wValue;
            string _paramDesc = "", _paramDocName = "";
            if (_ONTELB == "Y") {
                _paramDesc = "太陽城貴賓會申請表";
                _paramDocName = "太陽城貴賓會申請表";
            } else if (_ONTELB == "N") {
                _paramDesc = "Universal Group貴賓會申請表";
                _paramDocName = "Universal Group貴賓會申請表";
            }
            try {
                List<GetDocumentResult> agentDocLst = new List<GetDocumentResult>();
                agentDocLst.Add(new GetDocumentResult() {
                    RowID = 0,
                    wCageCodeIn = "1000000001",
                    wCompNo = 10,
                    wRefTable = "mAgent",
                    wRefRID = long.Parse(pAgentCodeIn),
                    wStatus = 'A',
                    wType = FileType.DOC.ToString(),
                    wUpdDt = DateTime.UtcNow.AddHours(8),
                    wCategory = "AGENT",
                    wDesc = _paramDesc,
                    wDocExt = "pdf",
                    wDocName = _paramDocName,
                    wUpdBy = 1000000000,
                    wSysRemark = "開戶表"
                });

                SetDocumentRt rt = new SetDocumentRt() {
                    bActionType = 'I',
                    pDocumentModel = agentDocLst,
                    pByteFile = pPDF,
                    bMainCompNo = 10
                };

                int? pErrCode = 0;
                string pMsg = string.Empty;

                _info.SetDocument(rt, ref pErrCode, ref pMsg);
            } catch (System.Exception _ex) {
                _info.Add_ErrorLog(0, 0, "GenAppForm", "error" + _ex.Message);
                throw new Exception(_ex.Message);
            }
        }
    }
}