using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using RollsMary.Data.Infos;
using RollsMary.Web.Helpers;

namespace RollsMary.Web {
    public partial class ActiveReport : System.Web.UI.Page {
        protected void Page_Load(object sender, EventArgs e) {

            if (!IsPostBack) {
                try {
                    string _token = Request.QueryString["token"];
                    string _fileName = string.Empty;
                    if (string.IsNullOrEmpty(_fileName)) {
                        _fileName = "Report";
                    }
                    if (string.IsNullOrEmpty(_token)) {
                        Response.Write("token is null");
                        return;
                    }
                    ReportInfo _info = new ReportInfo();
                  byte[]  _m_stream =   _info.GetActiveReport(_token);
                    Response.ContentType = "application/pdf; charset=utf-8";
                    Response.AddHeader("content-disposition", "inline; filename=" + _fileName);
                    Response.BinaryWrite(_m_stream.ToArray()); 

                }
                catch (Exception ex) {
                    SysUtil.WriteEvtLog("error", "ExcelReport-Page_Load", ex);
                    Response.Write(ex.Message);
                }
            }
        }
    }
}