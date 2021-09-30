using iTextSharp.text;
using iTextSharp.text.pdf;
using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using System.Web.Security;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace QueryBuilder {
    public partial class QueryResult : Page {
        protected void Page_Load(object sender, EventArgs e) {
            if (!IsPostBack) {
                if (Session["LoginType"] == null) {
                    FormsAuthentication.RedirectToLoginPage();
                    return;
                }

                string sQuery = Request.Params["query"];
                if (sQuery == null || sQuery == "") {
                    Response.Redirect("QueryBuilder.aspx");
                }

                DataSet dsResult = null;
                string sLoginName;
                string sPassword;
                if (Session["LoginType"].ToString() == "DB") {
                    string sLoginNameEncrypt = Session["DBLoginUser"].ToString();
                    string sPasswordEncrypt = Session["DBLoginPassword"].ToString();
                    sPassword = Class.CryptoGraphy.DecryptCipherTextToPlainText(sPasswordEncrypt);
                    sLoginName = Class.CryptoGraphy.DecryptCipherTextToPlainText(sLoginNameEncrypt);

                    hiddenlogintype.Value = "DB";
                    hiddenlogin.Value = sLoginNameEncrypt;
                    //hiddenlogintype.Value = sPasswordEncrypt;


                    string sConnectionString = String.Format(System.Configuration.ConfigurationManager.ConnectionStrings["TestDBLoginConnection"].ConnectionString, sLoginName, sPassword);
                    try {
                        dsResult = GetDataSet(sConnectionString, sQuery);
                    } catch (Exception ex) {
                        lblResult.Text = ex.Message;
                    }
                } else {
                    // Change connection string here if needed for windows login
                    sLoginName = Page.User.Identity.Name;
                    string sConnectionString = System.Configuration.ConfigurationManager.ConnectionStrings["TestWinLoginConnection"].ConnectionString;

                    try {
                        dsResult = GetDataSet(sConnectionString, sQuery);
                    } catch (Exception ex) {
                        lblResult.Text = ex.Message;
                    }
                }

                if (dsResult == null)
                    InsertLog(System.Configuration.ConfigurationManager.ConnectionStrings["ConnectInsertLog"].ConnectionString, PrepareInsertLogSQL(new DataSet(), sLoginName, sQuery));
                else
                    InsertLog(System.Configuration.ConfigurationManager.ConnectionStrings["ConnectInsertLog"].ConnectionString, PrepareInsertLogSQL(dsResult, sLoginName, sQuery));


                if (dsResult != null && dsResult.Tables.Count > 0) {
                    if (dsResult.Tables[0].Rows.Count == 0)
                        lblResult.Text = "No entry from the query";

                    else {
         
                        clsColumns[] columnsArray = new clsColumns[dsResult.Tables[0].Columns.Count];

                        for (int i = 0; i < dsResult.Tables[0].Columns.Count; i++) {
                            clsColumns columns = new clsColumns();
                            columns.headerName = dsResult.Tables[0].Columns[i].ColumnName;
                            columns.field = dsResult.Tables[0].Columns[i].ColumnName;
                            if (dsResult.Tables[0].Columns[i].DataType == typeof(decimal)) {
                                columns.filter = "agNumberColumnFilter";
              
                            } else if (dsResult.Tables[0].Columns[i].DataType == typeof(DateTime)) {
                                columns.filter = "agDateColumnFilter";
                       
                            } else {
                                columns.filter = "agTextColumnFilter";
                           
                            }


                            columnsArray[i] = columns;

                        }

                        hiddencolumns.Value = JsonConvert.SerializeObject(columnsArray);
                        hiddendata.Value = JsonConvert.SerializeObject(dsResult.Tables[0]);
                    }
                }
            }
        }

        class clsColumns {
            public string headerName;
            public string field;
            public string filter;
          
        }

       
        private string PrepareInsertLogSQL(DataSet dsResult, string sLoginName, string sQuery) {
            string json = JsonConvert.SerializeObject(dsResult);
            StringBuilder sb = new StringBuilder();
            string ip = GetIPAddress();
            if (ip == "::1")
                ip = GetLocalIPAddress();
            sb.Append("INSERT INTO [dbo].[eQueryReportLog] ([wQueryTime] ,[wLoginName] ,[wIP] ,[wQuery] ,[wResult])");
            sb.Append(" VALUES(");
            sb.Append("'" + DateTime.Now.ToString("yyyy/MM/dd HH:mm:ss") + "',");
            sb.Append("'" + sLoginName + "',");
            sb.Append("'" + ip + "',");
            sb.Append("'" + sQuery.Replace("'", "''") + "',");
            sb.Append("'" + json.Replace("'", "''") + "'");
            sb.Append(" )");
            return sb.ToString();
        }

        private int InsertLog(string ConnectionString, string SQL) {
            SqlConnection conn = new SqlConnection(ConnectionString);
            SqlDataAdapter da = new SqlDataAdapter();
            SqlCommand cmd = conn.CreateCommand();
            cmd.CommandText = SQL;
            conn.Open();
            int iResult = cmd.ExecuteNonQuery();
            conn.Close();
            return iResult;
        }

        private DataSet GetDataSet(string ConnectionString, string SQL) {
            SqlConnection conn = new SqlConnection(ConnectionString);

            SqlDataAdapter da = new SqlDataAdapter();

            conn.Open();
            SqlTransaction transaction = conn.BeginTransaction();
            SqlCommand cmd = conn.CreateCommand();
            cmd.Transaction = transaction;

            if (Properties.Settings.Default.QueryTimeoutInSecond > 0)
                cmd.CommandTimeout = Properties.Settings.Default.QueryTimeoutInSecond;
            cmd.CommandText = SQL;
            da.SelectCommand = cmd;
            DataSet ds = new DataSet();

            da.Fill(ds);
            transaction.Rollback();
            conn.Close();
            return ds;
        }

        protected string GetIPAddress() {
            System.Web.HttpContext context = System.Web.HttpContext.Current;

            string ipAddress = context.Request.ServerVariables["HTTP_X_FORWARDED_FOR"];

            if (!string.IsNullOrEmpty(ipAddress)) {
                string[] addresses = ipAddress.Split(',');
                if (addresses.Length != 0) {
                    return addresses[0];
                }
            }

            return context.Request.ServerVariables["REMOTE_ADDR"];
        }

        public static string GetLocalIPAddress() {
            string _IPv4Pattern = @"\A(25[0-5]|2[0-4]\d|[0-1]?\d?\d)(\.(25[0-5]|2[0-4]\d|[0-1]?\d?\d)){3}\z";
            // prefer local are connection ip first
            var _niLst = System.Net.NetworkInformation.NetworkInterface.GetAllNetworkInterfaces().Where(q => q.NetworkInterfaceType == System.Net.NetworkInformation.NetworkInterfaceType.Ethernet).ToList();

            var _localAreaNetworkLst = _niLst.Where(q => q.Name.Equals("Local Area Connection") || q.Name.Equals("區域連線"));
            if (_localAreaNetworkLst.Any()) {
                _niLst = _localAreaNetworkLst.ToList();
            }

            foreach (var i in _niLst) {
                foreach (var a in i.GetIPProperties().UnicastAddresses) {
                    if (Regex.IsMatch(a.Address.ToString(), _IPv4Pattern)) {
                        return a.Address.ToString();
                    }
                }
            }

            throw new Exception("No network adapters with an IPv4 address in the system!");
        }

        protected void ExportPDF(object sender, EventArgs e) {
            ExportToPdf(JsonConvert.DeserializeObject<DataTable>(hiddendata.Value));
        }

        public void ExportToPdf(DataTable dt) {

            Rectangle PageSize = iTextSharp.text.PageSize.A4.Rotate();
            int iMarginLeft = 10;
            int iMarginRight = 10;
            int iMarginTop = 10;
            int iMarginBottom = 15;
            int iColumnOnePage = Properties.Settings.Default.PDFMaxColumnInAPage;

            Document document = new Document(iTextSharp.text.PageSize.A4.Rotate(), iMarginLeft, iMarginRight, iMarginTop, iMarginBottom);
            MemoryStream myMemoryStream = new MemoryStream();
            PdfWriter writer = PdfWriter.GetInstance(document, myMemoryStream);
            string sWatermark;
            if (hiddenlogintype.Value == "DB") {
                string sLoginNameEncrypt = hiddenlogin.Value;
                sWatermark = Class.CryptoGraphy.DecryptCipherTextToPlainText(sLoginNameEncrypt);
            } else
                sWatermark = Page.User.Identity.Name;
            PdfWriterEvents writerEvent = new PdfWriterEvents(sWatermark);
            writer.PageEvent = writerEvent;
            document.Open();
            iTextSharp.text.Font font5 = iTextSharp.text.FontFactory.GetFont(FontFactory.HELVETICA, 5);

            PdfPTable table = new PdfPTable(dt.Columns.Count);
            table.Complete = false;
            table.HeaderRows = 1;

            List<float> listWidth = new List<float>();
            for (int i = 0; i < dt.Columns.Count; i++) {
                listWidth.Add((PageSize.Width - iMarginLeft - iMarginRight) / iColumnOnePage);
            }

            table.SetWidths(listWidth.ToArray());
            table.SetTotalWidth(listWidth.ToArray());
            table.SetWidthPercentage(listWidth.ToArray(), PageSize);
            foreach (DataColumn c in dt.Columns) {
                PdfPCell cell = new PdfPCell(new Phrase(c.ColumnName, font5));
                table.AddCell(cell);
            }

            foreach (DataRow r in dt.Rows) {
                foreach (DataColumn c in dt.Columns) {
                    PdfPCell cell = new PdfPCell(new Phrase(r[c.ColumnName].ToString(), font5));
                    table.AddCell(cell);
                }
            }

            table.Complete = true;

            List<int> listStartRow = new List<int>();
            float fPageHeightRemaining = PageSize.Height - table.HeaderHeight - iMarginTop - iMarginBottom;
            listStartRow.Add(1);
            for (int i = 0; i <= table.Rows.Count; i++) {
                if (fPageHeightRemaining - table.GetRowHeight(i) < 0) {
                    listStartRow.Add(i);
                    fPageHeightRemaining = PageSize.Height - table.HeaderHeight - iMarginTop - iMarginBottom;
                } else {
                    fPageHeightRemaining = fPageHeightRemaining - table.GetRowHeight(i);
                }
            }


            for (int i = 0; i < listStartRow.Count; i++) {
                int iStartRow = listStartRow[i];
                int iEndRow;

                if (i + 1 < listStartRow.Count) {

                    iEndRow = listStartRow[i + 1];
                } else {
                    iEndRow = table.Rows.Count;
                }

                for (int j = 0; j < table.NumberOfColumns; j += iColumnOnePage) {
                    if (j != 0 || i != 0)
                        document.NewPage();

                    if (j + iColumnOnePage - 1 < table.NumberOfColumns - 1) {
                        // write row header 
                        table.WriteSelectedRows(j, j + iColumnOnePage, 0, 1, iMarginLeft, PageSize.Height - iMarginTop, writer.DirectContent);
                        // write data cells 
                        table.WriteSelectedRows(j, j + iColumnOnePage, iStartRow, iEndRow, iMarginLeft, PageSize.Height - iMarginTop - table.HeaderHeight, writer.DirectContent);
                    } else {
                        // write row header 
                        table.WriteSelectedRows(j, table.NumberOfColumns, 0, 1, iMarginLeft, PageSize.Height - iMarginTop, writer.DirectContent);
                        // write data cells 
                        table.WriteSelectedRows(j, table.NumberOfColumns, iStartRow, iEndRow, iMarginLeft, PageSize.Height - iMarginTop - table.HeaderHeight, writer.DirectContent);
                    }
                }
            }

            document.Close();
            Response.Clear();
            Response.ContentType = "Application/pdf";
            Response.AddHeader("Content-Disposition", "attachment; filename=" + ((pdffileName.Value.Trim() == "" || pdffileName.Value.Trim() == ".pdf") ? "exportpdffile.pdf" : pdffileName.Value + (pdffileName.Value.EndsWith(".pdf") ? "" : ".pdf")));
            Response.BinaryWrite(myMemoryStream.ToArray());
            // myMemoryStream.WriteTo(Response.OutputStream); //works too
            Response.Flush();
            Response.Close();
            Response.End();

        }

        class PdfWriterEvents : IPdfPageEvent {
            string watermarkText = string.Empty;
            Font font = iTextSharp.text.FontFactory.GetFont(FontFactory.HELVETICA, 5);
            PdfContentByte cb;
            PdfTemplate template;

            public PdfWriterEvents(string watermark) {
                watermarkText = watermark;
            }

            public void OnOpenDocument(PdfWriter writer, Document document) {
                cb = writer.DirectContent;
                template = cb.CreateTemplate(50, 50);

            }
            public void OnCloseDocument(PdfWriter writer, Document document) {
                //base.OnCloseDocument(writer, document);

                template.BeginText();
                template.SetFontAndSize(font.BaseFont, font.Size);
                template.SetTextMatrix(0, 0);
                template.ShowText("" + (writer.PageNumber));
                template.EndText();
            }
            public void OnStartPage(PdfWriter writer, Document document) {
                float fontSize = 60;
                float xPosition = 250;
                float yPosition = 400;
                float angle = 45;

                try {
                    PdfContentByte under = writer.DirectContentUnder;
                    BaseFont baseFont = BaseFont.CreateFont(BaseFont.HELVETICA, BaseFont.WINANSI, BaseFont.EMBEDDED);
                    under.BeginText();
                    under.SetColorFill(BaseColor.LIGHT_GRAY);
                    under.SetFontAndSize(baseFont, fontSize);
                    under.ShowTextAligned(PdfContentByte.ALIGN_CENTER, WaterMarkString(watermarkText, 12), xPosition, yPosition, angle);
                    under.ShowTextAligned(PdfContentByte.ALIGN_CENTER, WaterMarkString(watermarkText, 20), document.PageSize.Width / 2, document.PageSize.Height / 2, angle);
                    under.ShowTextAligned(PdfContentByte.ALIGN_CENTER, WaterMarkString(watermarkText, 12), xPosition + 400, yPosition - 200, angle);
                    under.EndText();
                } catch (Exception ex) {
                    Console.Error.WriteLine(ex.Message);
                }
            }

            private string WaterMarkString(string watermark, int min_length) {

                string rtn = watermark;
                while (rtn.Length < min_length) {
                    rtn = rtn + Environment.NewLine + watermark;
                }

                return rtn;

            }

            public void OnEndPage(PdfWriter writer, Document document) {

                //base.OnEndPage(writer, document);

                int pageN = writer.PageNumber;
                String text = "Page " + pageN.ToString() + " of ";
                float len = font.BaseFont.GetWidthPoint(text, font.Size);

                iTextSharp.text.Rectangle pageSize = document.PageSize;

                cb.SetRGBColorFill(100, 100, 100);

                cb.BeginText();
                cb.SetFontAndSize(font.BaseFont, font.Size);
                cb.SetTextMatrix(document.LeftMargin, pageSize.GetBottom(document.BottomMargin - 5));
                cb.ShowText(text);

                cb.EndText();

                cb.AddTemplate(template, document.LeftMargin + len, pageSize.GetBottom(document.BottomMargin - 5));
            }
            public void OnParagraph(PdfWriter writer, Document document, float paragraphPosition) { }
            public void OnParagraphEnd(PdfWriter writer, Document document, float paragraphPosition) { }
            public void OnChapter(PdfWriter writer, Document document, float paragraphPosition, Paragraph title) { }
            public void OnChapterEnd(PdfWriter writer, Document document, float paragraphPosition) { }
            public void OnSection(PdfWriter writer, Document document, float paragraphPosition, int depth, Paragraph title) { }
            public void OnSectionEnd(PdfWriter writer, Document document, float paragraphPosition) { }
            public void OnGenericTag(PdfWriter writer, Document document, Rectangle rect, String text) { }

        }
    }
}