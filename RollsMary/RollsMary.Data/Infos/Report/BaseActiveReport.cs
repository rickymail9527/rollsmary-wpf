using DataDynamics.ActiveReports.Document;
using DataDynamics.ActiveReports.Export.Pdf;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Resources;
using System.Threading;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.Report {

    public class BaseActiveReport {
        protected NameValueCollection __valCollect;
        protected ResourceManager __rm = null;
        protected string __showReturn, __reportName;
        protected string __param = "";
        protected string __token = "";
        protected string __compGroupName = "";
        protected string __compGroupEName = "";
        protected string __timeZoneId = "China Standard Time";
        protected short __timeZoneDiff = 0;
        protected DateTime __localDateTimeNow = DateTime.Now;
        protected string __compMainShortName = string.Empty;
        protected string __compMainShortEName = string.Empty;
        protected bool __isMacauTime = true;
        protected int pCompMainNo = 10;
        protected string __currDirectory;
        protected Dictionary<string, string> langDict;
        protected List<GetLookUpLangResult> __lookupLangList = new List<GetLookUpLangResult>();
        /// <summary>
        /// 2019-07-19 14:23:04 用於Check是否是SCM的DB, SCM的DB時, 有些Report不用顯示某些內容
        /// </summary>
        protected bool __IsTelB = false;

        public NameValueCollection ValCollect {
            get {
                return __valCollect;
            }
            set {
                __valCollect = value;
            }
        }

        // Properties

        #region Properties

        protected long pRowID = 0;
        protected int pCompNo = 0;
        protected string pCageCodeIn = string.Empty;
        protected DateTime pDate = new DateTime(1900, 1, 1);
        protected DateTime? pFDate = new DateTime(1900, 1, 1);
        protected DateTime? pTDate = new DateTime(1900, 1, 1);
        protected decimal pAmt = 0;
        protected int pHour = 0;
        protected int pFromNum = 0;
        protected int pToNum = 0;
        protected int pDeductExpOpt = 3;              // Default Deduct All Expense
        protected string pSearchType = string.Empty;
        protected string pAccType = string.Empty;
        protected string pAgentCodeIn = string.Empty;
        protected string pAgentCodeIns = string.Empty;
        protected string pFAgentCode = string.Empty;
        protected string pTAgentCode = string.Empty;
        protected string pCompanies = string.Empty;
        protected string pCages = string.Empty;
        protected string pShowSubLevel = string.Empty;
        protected string pShowAll = string.Empty;
        protected string pShowReturn = string.Empty;
        protected string pRefNo = string.Empty;
        protected string pShift = "";
        protected string pLineGrp = "";
        protected string pShowAllString = string.Empty;
        protected string pCompaniesStr = string.Empty;
        protected string bCageCodeIn = "";
        protected string pType = "";
        protected string pSelectedCompany = "";
        protected string pYearMth = "";
        protected string pSeqNo = "";
        protected string pExpCode = "";
        protected string pGrpCardMode = "";
        protected string pIsAllLine = "";
        protected string pIsViewAll = "";
        protected string pYrMth = "";
        protected string pYear = "";
        protected string pUpdBy = "";
        protected string pStatus = "";
        protected string pLevelSet = "";
        protected string pWatermark = "";
        protected string pAgentCode = String.Empty;
        protected string pMode = "";
        protected DateTime pSettleDate = new DateTime(1900, 1, 1);
        protected string pSettleTranNo = "";
        protected string pCompLst = "";
        protected string pCommRateLst = "";
        protected string pPrtGrp = "";
        protected string pKioskType = "N";
        protected string pInstantCardCodeIn = "";
        protected string pLocationGrp = "";
        protected decimal pGlobalPointFxRate = 0;
        protected string pSettleType = "";
        protected string pDrinkRateLst = "";
        protected string pLangCode = "";
        protected string pRollSource = "";
        protected string pIncludeInactiveAccount = "N";

        #endregion Properties

        protected void InitParam() {
            __currDirectory = System.AppDomain.CurrentDomain.BaseDirectory;
            /*
            var _qLookup = _wcf.GetMLookUpByType("LineGrpName", (pLineGrp ?? ""));
            if (__valCollect["pCompMainNo"] is string) if (!Int32.TryParse(__valCollect["pCompMainNo"].ToString(), out pCompMainNo)) pCompMainNo = 10;
            if (_qLookup.Any()) {
                __compGroupName = _qLookup.FirstOrDefault().wTitle;
            }
            if (_wcf.GetMCompany().Where(q => q.wCompNo == pCompMainNo).Count() >= 0) {
                mCompany _compMain = _wcf.GetMCompany().Where(q => q.wCompNo == pCompMainNo).FirstOrDefault();
                __timeZoneId = _compMain.wTimeZoneId;
                __compMainShortName = _compMain.wCName;
                __timeZoneDiff = (short)TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).BaseUtcOffset.Hours;
                __localDateTimeNow = DateTime.UtcNow.AddHours(__timeZoneDiff);
                __isMacauTime = __timeZoneDiff == 8 ? true : false;
            }
            __compGroupName += _wcf.GetMSysTableByItemCode("COMPANY_GROUP").FirstOrDefault().wValue;
             * */
            try {
                ReportInfo _info = new ReportInfo();
                var _qLookup = _info.GetRptLookUpList((pLineGrp ?? ""), "LineGrpName", "", "Y");
                if (__valCollect["pCompMainNo"] is string) if (!Int32.TryParse(__valCollect["pCompMainNo"].ToString(), out pCompMainNo)) pCompMainNo = 10;
                if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();

                __lookupLangList = _info.GetLookUpLang("", "", pLangCode).Where(q => q.wType == "TT_COMPANY" ||
                                                                                    q.wType == "TT_LOCATION" ||
                                                                                    q.wType == "TT_LINEGRP" ||
                                                                                    q.wType == "TT_COMPANY_GRP" ||
                                                                                    q.wType == "TT_TRAN_TYPE" ||
                                                                                    q.wType == "TT_ROLLSOURCE").ToList();

                if (_qLookup.Any()) {
                    __compGroupName = _qLookup.FirstOrDefault().wTitle;
                }
                var _compMain = _info.GetCompany(pCompMainNo);
                if (_compMain != null) {
                    __timeZoneId = _compMain.wTimeZoneId;
                    //__compMainShortName = _compMain.wCName;
                    //__compMainShortEName = _compMain.wEName;
                    __timeZoneDiff = (short)TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).BaseUtcOffset.Hours;
                    __localDateTimeNow = DateTime.UtcNow.AddHours(__timeZoneDiff);
                    __isMacauTime = __timeZoneDiff == 8 ? true : false;
                }
                if (__lookupLangList != null) {
                    __compMainShortName = __lookupLangList.Where(q => q.wType == "TT_COMPANY" && q.wCode == pCompMainNo.ToString()).Select(s => s.wTitle).FirstOrDefault() ?? "";
                    __compGroupName += __lookupLangList.Where(q => q.wType == "TT_COMPANY_GRP").Select(s => s.wTitle).FirstOrDefault() ?? __compGroupName;
                }

                //2019-07-19 14:23:04用於Check是否是SCM的DB, SCM的DB時, 有些Report不用顯示某些內容
                __IsTelB = false;
                var _OnTelb = _info.GetRptSysTableFirst("ON_TELB");
                if (_OnTelb != null && _OnTelb.wCompNo == 0 && _OnTelb.wType == "SYS"&&!string.IsNullOrEmpty(_OnTelb.wValue)) {
                    __IsTelB = _OnTelb.wValue == "Y";
                    if (__IsTelB) {
                        string _appLang = "zh-SG";
                        Thread.CurrentThread.CurrentCulture = CultureInfo.CreateSpecificCulture(_appLang);
                        Thread.CurrentThread.CurrentUICulture = CultureInfo.CreateSpecificCulture(_appLang);
                    }
                }

                //__compGroupName += _info.GetMSysTableByItemCode("COMPANY_GROUP").FirstOrDefault().wValue;
                //__compGroupName += _info.GetSysValueByItemCode("COMPANY_GROUP");
                //__compGroupEName += _info.GetSysValueByItemCode("COMPANY_GROUP_ENG");
            } catch (Exception ex) {
                AcsUtils.WriteEvtLog(ex.Message, ex);
                throw new Exception(ex.Message);
            }
        }

        protected int[] StringArrayToIntArray(string[] str) {
            int[] _rtn = new int[str.Length];
            for (int i = 0; i < str.Length; i++) {
                _rtn[i] = Convert.ToInt32(str[i]);
            }
            return _rtn;
        }

        protected byte[] ExportPDF(Document _document, bool pDirectOutput = false) {
            System.IO.MemoryStream m_stream = new System.IO.MemoryStream();
            PdfExport pdf = new DataDynamics.ActiveReports.Export.Pdf.PdfExport();
            //pdf.Security.Encrypt = true;
            //pdf.Security.UserPassword = "acs";
            //pdf.Security.Permissions = PdfPermissions.None;
            //pdf.Security.Use128Bit = true;

            string _fileName = __reportName + "Report.pdf";

            pdf.Export(_document, m_stream);
            m_stream.Position = 0;
            return m_stream.ToArray();
        }

        protected byte[] PrintNotRecord() {
            return null;
        }

        protected byte[] PrintKioskNotRecord() {
            //XElement __responseXml = new XElement("Empty");
            //__responseXml = new XElement("result",
            //                   new XElement("Msg", "Success"),
            //                   new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")),
            //                   new XElement("Count", 0));

            //Response.Write(__responseXml.ToString());
            XElement __responseXml = new XElement("Empty");
            __responseXml = new XElement("result",
                               new XElement("Msg", "Success"),
                               new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                               new XElement("Count", 0));

            //Response.Write(__responseXml.ToString());
            MemoryStream ms = new MemoryStream();
            __responseXml.Save(ms, System.Xml.Linq.SaveOptions.None);
            return ms.ToArray();
        }

        public byte[] PrintMsgPDFDocument(string pMsg) {
            XElement __responseXml = new XElement("Empty");
            __responseXml = new XElement("result",
                               new XElement("Msg", pMsg),
                               new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));

            MemoryStream ms = new MemoryStream();
            __responseXml.Save(ms, System.Xml.Linq.SaveOptions.None);
            return ms.ToArray();
        }

        private static byte[] _emptyPDFDocument;

        public byte[] EmptyPDFDocument {
            get {
                if (_emptyPDFDocument == null) {
                    _emptyPDFDocument = ExportPDF(new Document());
                }
                return _emptyPDFDocument;
            }
        }

        protected Bitmap rotateImage(Bitmap b, float angle) {
            //create a new empty bitmap to hold rotated image
            Bitmap returnBitmap = new Bitmap(b.Width, b.Height);
            //make a graphics object from the empty bitmap
            Graphics g = Graphics.FromImage(returnBitmap);
            //move rotation point to center of image
            g.TranslateTransform((float)b.Width / 2, (float)b.Height / 2);
            //rotate
            g.RotateTransform(angle);
            //move image back
            g.TranslateTransform(-(float)b.Width / 2, -(float)b.Height / 2);
            //draw passed in image onto graphics object
            g.DrawImage(b, new Point(0, 0));
            return returnBitmap;
        }

        protected void AddLangDict(string key, string lang) {
            if (langDict.Keys.Contains(key))
                return;
            else {
                langDict.Add(key, lang);
            }
        }
    }
}