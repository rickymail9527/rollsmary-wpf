using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using RollsMary.Data.Infos;
using RollsMary.Web.Helpers;

namespace RollsMary.Web {
    public partial class ExcelExport : System.Web.UI.Page {
        protected void Page_Load(object sender, EventArgs e) {
            if (!IsPostBack) {
                try {
                    string _token = Request.QueryString["token"];
                    string _isexportpdf = Request.QueryString["isExportPDF"];

                    string _fileName = string.Empty;
                    if (string.IsNullOrEmpty(_fileName)) {
                        _fileName = "Report";
                    }
                    if (string.IsNullOrEmpty(_token)) {
                        Response.Write("token is null");
                        return;
                    }
                    ReportInfo _info = new ReportInfo();
                    byte[] _m_stream = _info.GetExcelReport(_token);

                    if (!string.IsNullOrEmpty(_isexportpdf) && _isexportpdf == "Y") {  // Export to PDF
                        Response.ContentType = "application/pdf; charset=utf-8";
                        Response.AddHeader("content-disposition", "inline; filename=" + _fileName);
                        Response.BinaryWrite(_m_stream.ToArray());
                    } 
                    else {
                        _fileName = _fileName + "Report.xlsx";
                        Response.ContentType = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";
                        Response.AddHeader("Content-Disposition", "attachment; filename=" + _fileName);

                        MemoryStream ms = new MemoryStream(_m_stream);
                        Response.AddHeader("Content-Length", ms.Length.ToString());
                        ms.WriteTo(Response.OutputStream);
                    }


                }
                catch (Exception ex) {
                    SysUtil.WriteEvtLog("error", "ExcelReport-Page_Load", ex);
                    Response.Write(ex.Message);
                }
            }
        }
    }
}