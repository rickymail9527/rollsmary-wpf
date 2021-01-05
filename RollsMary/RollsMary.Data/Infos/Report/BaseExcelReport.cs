using DataDynamics.ActiveReports.Export.Pdf;
using GemBox.Spreadsheet;
//using Ghostscript.NET;
//using Ghostscript.NET.Rasterizer;
using iTextSharp.text.pdf;
using Microsoft.Office.Interop.Excel;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Drawing.Imaging;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Threading;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.Report {

    public class BaseExcelReport {
        protected NameValueCollection __valCollect;
        protected string __showReturn, __reportName;
        protected string __compGroupName;
        protected string __compGroupEName;
        protected string __timeZoneId = "China Standard Time";
        protected short __timeZoneDiff = 0;
        protected DateTime __localDateTimeNow = DateTime.Now;
        protected string __compMainName = string.Empty;
        protected string __compMainEName = string.Empty;
        protected int __compMainNo = 0;
        protected string __compLineGrp;
        protected bool __isMacauTime = true;
        protected string __currDirectory;
        protected ExcelFile __excel;
        /// <summary>
        /// 2019-07-19 14:23:04 用於Check是否是SCM的DB, SCM的DB時, 有些Report不用顯示某些內容
        /// </summary>
        protected bool __IsTelB = false;
        ////protected List<GetRptLangResult> __langList = new List<GetRptLangResult>();

        // Properties

        #region Properties

        protected byte[] __streamArr = new byte[0];

        protected int pCompNo = 0;
        protected string pCageCodeIn = "";
        protected int pCompMainNo = 10;
        protected DateTime pDate = new DateTime(1900, 1, 1);
        protected DateTime? pFDate = new DateTime(1900, 1, 1);
        protected DateTime? pTDate = new DateTime(1900, 1, 1);
        protected string pIsSummary = string.Empty;
        protected decimal pAmt = 0;
        protected int pHour = 0;
        protected long pUpdByInt = 0;
        protected string pSearchType = string.Empty;
        protected string pAccType = string.Empty;
        protected string pAgentCName = string.Empty;
        protected string pAgentCodeIns = string.Empty;
        protected string pAgentCodeIn = string.Empty;
        protected string pLabels = string.Empty;
        protected string pAgentCode = string.Empty;
        protected string pDeptCode = string.Empty;
        protected string pCurrCode = string.Empty;
        protected string pFAgentCode = string.Empty;
        protected string pTAgentCode = string.Empty;
        protected string pCompanies = string.Empty;
        protected string pCages = string.Empty;
        protected string pShowAll = string.Empty;
        protected string pShowReturn = string.Empty;
        protected string pRefNo = string.Empty;
        protected string pShift = "";
        protected string pResponse = string.Empty;
        protected string pStatus = "";
        protected string pLineGrp = "";
        protected string pShowAllString = string.Empty;
        protected string pCompaniesStr = string.Empty;
        protected string pIncludeBFExp = "";
        protected string bCageCodeIn = "";
        protected string pCardCodeIn = "";
        protected string pType = "";
        protected string pTranType = string.Empty;
        protected string pSelectedCompany = "";
        protected string pYearMth = "";
        protected string pFromYearMth = "";
        protected string pToYearMth = "";
        protected string pExpCode = "";
        protected string pExpGroup = "";
        protected string pPrtGrp = "";
        protected string pIsAllLine = "";
        protected string pIsViewAll = "";
        protected string pYear = "";
        protected string pMonth = String.Empty;
        protected string pUpdBy = "";
        protected string pRecSave = ""; //Y/N
        protected string pRowCompNo = String.Empty;
        protected string pConfirmUpdate = String.Empty;
        protected int pAgentLevel = 0;
        protected string pShowSubLevel = String.Empty;
        protected string pAgentSubLevelCName = String.Empty;
        protected string pShowLineGrp = "";
        protected string pIncludeOthLineGrp = "";
        protected string pMType = "";
        protected int pIssueInterestDay = 0;
        protected string pKioskType = "N";
        protected DateTime pSettleDate = new DateTime(1900, 1, 1);
        protected string pGenerateData = string.Empty;
        protected string pShowNonSettle = string.Empty;
        protected string pOperateRefNo = string.Empty;
        protected string pInstantCardCodeIn = "";
        protected string pSeason = string.Empty;
        protected string pLocation = string.Empty;
        protected string pIncludeDecimal = string.Empty;
        protected string pLocationGrp = string.Empty;
        protected string pForeignTourNo = string.Empty;
        protected string bUsrId = string.Empty;
        protected string pWatermark = string.Empty;
        protected string pCompLst = string.Empty;
        protected string pCommRateLst = string.Empty;
        protected string pMode = string.Empty;
        protected string pSettleTranNo = string.Empty;
        protected int pDeductExpOpt = 0;
        protected decimal pGlobalPointFxRate = 0;
        protected string pSettleType = string.Empty;
        protected string pDrinkRateLst = string.Empty;
        protected string pSeqNo = string.Empty;
        protected int pFromNum = 0;
        protected int pToNum = 0;
        protected string pLangCode;
        protected Dictionary<string, string> langDict;
        protected Dictionary<string, string> lookUplangDict;
        protected string pChipCode = string.Empty;
        protected string pPlayType = string.Empty;
        protected string pCustType = string.Empty;
        protected string pRollSource = string.Empty;
        protected string pIsCurMarketRate = "N";
        protected string pIsShowComp_F = "Y";
        protected string pIncludeNonSettle = "N";
        protected string pUsrId = string.Empty;
        protected string pUsrCName = string.Empty;
        protected int pUsrRid = 0;
        protected int pAgentRid = 0;
        protected long pTeamRid = 0;
        protected string pRegion = string.Empty;
        protected string pIncludeInactiveAccount = string.Empty;
        //2019-07-12 OP#31598 Add 報表: 股東下線設定->操作日誌報表  修改類型
        protected string pLogGroup = "";
        protected DateTime? pIssueFDate = new DateTime(1900, 1, 1);
        protected DateTime? pIssueTDate = new DateTime(2099, 1, 1);
        protected DateTime? pRedeemFDate = new DateTime(1900, 1, 1);
        protected DateTime? pRedeemTDate = new DateTime(2099, 1, 1);
        protected DateTime? pCancelFDate = new DateTime(1900, 1, 1);
        protected DateTime? pCancelTDate = new DateTime(2099, 1, 1);


        #endregion Properties

        public BaseExcelReport() {
            //Get Update: http://www.gemboxsoftware.com/Spreadsheet/downloads/BugFixes.htm
            //SpreadsheetInfo.SetLicense("E3JO-RSCT-88B0-LGZ6");3.7
            SpreadsheetInfo.SetLicense("E43Z-JVGL-CTRJ-1YHT"); //4.2
            // __valCollect = valCollect;
            __currDirectory = System.AppDomain.CurrentDomain.BaseDirectory;
            __excel = new ExcelFile();
            __excel.GroupMethodsAffectedCellsLimit = 50000;
        }

        protected void InitParam() {
            try {
                ReportInfo _info = new ReportInfo();
                var _qLookup = _info.GetRptLookUpList((pLineGrp ?? ""), "LineGrpName", "", "Y");
                if (__valCollect["pCompMainNo"] is string) if (!Int32.TryParse(__valCollect["pCompMainNo"].ToString(), out pCompMainNo)) pCompMainNo = 10;

                __compLineGrp = pLineGrp ?? "";
                if (_qLookup.Any()) {
                    //__compGroupName = _qLookup.FirstOrDefault().wTitle;
                    __compGroupName = _qLookup.Where(q => q.wUserLineGrp == (pLineGrp ?? "")).FirstOrDefault().wTitle;

                }
                var _compMain = _info.GetCompany(pCompMainNo);
                if (_compMain != null) {
                    __timeZoneId = _compMain.wTimeZoneId;
                    __compMainName = _compMain.wCName;
                    __compMainEName = _compMain.wEName;
                    __compMainNo = _compMain.wCompNo;
                    __timeZoneDiff = (short)TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).BaseUtcOffset.Hours;
                    __localDateTimeNow = DateTime.UtcNow.AddHours(__timeZoneDiff);
                    __isMacauTime = __timeZoneDiff == 8 ? true : false;
                }

                //__compGroupName += _info.GetMSysTableByItemCode("COMPANY_GROUP").FirstOrDefault().wValue;
                __compGroupName += _info.GetSysValueByItemCode("COMPANY_GROUP");
                __compGroupEName = _info.GetSysValueByItemCode("COMPANY_GROUP_ENG");

                //2019-07-19 14:23:04用於Check是否是SCM的DB, SCM的DB時, 有些Report不用顯示某些內容
                __IsTelB = false;
                var _OnTelb = _info.GetRptSysTableFirst("ON_TELB");
                if (_OnTelb != null && _OnTelb.wCompNo == 0 && _OnTelb.wType == "SYS" && !string.IsNullOrEmpty(_OnTelb.wValue)) {
                    __IsTelB = _OnTelb.wValue == "Y";
                    if (__IsTelB) {
                        string _appLang = "zh-SG";
                        Thread.CurrentThread.CurrentCulture = CultureInfo.CreateSpecificCulture(_appLang);
                        Thread.CurrentThread.CurrentUICulture = CultureInfo.CreateSpecificCulture(_appLang);
                    }
                }
            } catch (Exception ex) {
                AcsUtils.WriteEvtLog(ex.Message, ex);
                throw new Exception(ex.Message);
            }
        }

        protected static void CheckCell(ExcelWorksheet pWs, string pColoum, string pRowNumStr) {
            if ((decimal)pWs.Cells[pColoum + pRowNumStr].Value == 0) {
                pWs.Cells[pColoum + pRowNumStr].Value = "-";
            } else
                pWs.Cells[pColoum + pRowNumStr].Style.NumberFormat = "#,##0.00;-#,##0.00";
        }

        protected string BuildRewardStr(decimal pBet, decimal pWL) {
            string _rtn = string.Empty;
            int _rewardCoupon = 0;
            int _rewardRoom = 0;
            int _rewardTicket = 0;
            if (pBet >= 80000000) _rewardTicket++;
            else if (pBet >= 20000000) _rewardRoom++;
            else if (pBet >= 5000000) _rewardCoupon++;
            if (pWL >= 80000000) _rewardTicket++;
            else if (pWL >= 20000000) _rewardRoom++;
            else if (pWL >= 5000000) _rewardCoupon++;

            _rtn = (_rewardTicket > 0) ? String.Format(Lang.txtWinLossReward_AirTicket, _rewardTicket.ToString()) + " " : "";
            _rtn += (_rewardRoom > 0) ? String.Format(Lang.txtWinLossReward_RoomReservation, _rewardRoom.ToString()) + " " : "";
            _rtn += (_rewardCoupon > 0) ? String.Format(Lang.txtWinLossReward_Coupon, (_rewardCoupon * 1000).ToString()) + " " : "";
            _rtn = (!string.IsNullOrEmpty(_rtn)) ? Lang.txtSuggestedReward + " " + _rtn : _rtn;
            return _rtn;
        }

        protected int[] StringArrayToIntArray(string[] str) {
            int[] _rtn = new int[str.Length];
            for (int i = 0; i < str.Length; i++) {
                _rtn[i] = Convert.ToInt32(str[i]);
            }
            return _rtn;
        }

        protected string GetTranTypeDisplayName(string type) {
            string _tranType = String.Empty;
            switch (type) {
                case "SO":
                    _tranType = Lang.txtSO;
                    break;

                case "IO":
                    _tranType = Lang.txtTranGroupI;
                    break;

                case "TSO":
                    _tranType = Lang.txtInsSave;
                    break;

                case "CWO":
                    _tranType = Lang.txtIOUTranTypeLst;
                    break;

                default:
                    _tranType = Lang.txtRollTypeCodeCIOU;
                    break;
            }
            return _tranType;
        }

        public string GetWeekName(DateTime DDate) {
            if (DDate.DayOfWeek == DayOfWeek.Monday) {
                return "Monday";
            } else if (DDate.DayOfWeek == DayOfWeek.Tuesday) {
                return "Tuesday";
            } else if (DDate.DayOfWeek == DayOfWeek.Wednesday) {
                return "Wednesday";
            } else if (DDate.DayOfWeek == DayOfWeek.Thursday) {
                return "Thursday";
            } else if (DDate.DayOfWeek == DayOfWeek.Friday) {
                return "Friday";
            } else if (DDate.DayOfWeek == DayOfWeek.Saturday) {
                return "Saturday";
            } else {
                return "Sunday";
            }
        }

        public string GetMonthName(String month) {
            if (month == "01") {
                return "JAN";
            } else if (month == "02") {
                return "FEB";
            } else if (month == "03") {
                return "MAR";
            } else if (month == "04") {
                return "APR";
            } else if (month == "05") {
                return "MAY";
            } else if (month == "06") {
                return "JUN";
            } else if (month == "07") {
                return "JUL";
            } else if (month == "08") {
                return "AUG";
            } else if (month == "09") {
                return "SEP";
            } else if (month == "10") {
                return "OCT";
            } else if (month == "11") {
                return "NOV";
            } else {
                return "DEC";
            }
        }

        public decimal GetThousand(decimal value) {
            return value / 10000;
        }

        protected void AddLangDict(string key, string value) {
            if (!langDict.ContainsKey(key))
                langDict.Add(key, value);
            else
                langDict[key] = value;
        }
        protected void AddLookUpLangDict(string key, string value) {
            if (!lookUplangDict.ContainsKey(key))
                lookUplangDict.Add(key, value);
            else
                lookUplangDict[key] = value;
        }

        #region ExportExcel

        protected byte[] ExportExcelStream(ExcelFile excelFile) {
            string _fileName = __reportName ?? string.Empty + "Report.xlsx";

            MemoryStream ms = new MemoryStream();
            excelFile.SaveXlsx(ms);


            //ms.WriteTo(Response.OutputStream);
            return ms.ToArray();
        }

        #endregion ExportExcel

        protected string GetExcelColumnName(int columnNumber) {
            int dividend = columnNumber;
            string columnName = String.Empty;
            int modulo;

            while (dividend > 0) {
                modulo = (dividend - 1) % 26;
                columnName = Convert.ToChar(65 + modulo).ToString() + columnName;
                dividend = (int)((dividend - modulo) / 26);
            }

            return columnName;
        }

        #region for Rove and RoveTran

        /// <summary>
        /// First 名 中文全名：e.g.張學友，返回名字  學友
        /// </summary>
        protected string GetGivenNameFromCName(string pCName) {
            try {
                string _firstName = string.Empty;
                if (string.IsNullOrEmpty(pCName)) {
                    return string.Empty;
                }
                pCName = pCName.Trim();
                if ((int)pCName[0] > 127) {
                    _firstName = pCName.Substring(1, pCName.Length - 1);
                    return _firstName;
                } else {
                    if (pCName.Contains(' ')) {
                        int _index = pCName.IndexOf(' ');
                        _firstName = pCName.Substring(_index + 1, pCName.Length - _index - 1);
                        return _firstName;
                    }
                    return string.Empty;
                }
            } catch (Exception) {
                return pCName;
            }
        }

        /// <summary>
        /// last name 姓 中文全名：e.g.張學友，返回姓 張
        /// </summary>
        protected string GetFamilyNameFromCName(string pCName) {
            try {
                string _lastName = string.Empty;
                if (string.IsNullOrEmpty(pCName)) {
                    return string.Empty;
                }
                pCName = pCName.Trim();
                if ((int)pCName[0] > 127) {
                    _lastName = pCName.Substring(0, 1);
                    return _lastName;
                } else {
                    if (pCName.Contains(' ')) {
                        string[] _arr = pCName.Split(' ');
                        if (_arr.Count() > 0) {
                            _lastName = _arr[0];
                            return _lastName;
                        }
                    }
                    return pCName;
                }
            } catch (Exception) {
                return string.Empty;
            }
        }

        /// <summary>
        //PASSPORT 護照, PERMIT 通行證, MOID 澳門居民身份証 ,HKID 香港居民身份証, CNID 中國居民身份証
        /// </summary>
        protected string GetIDTypeName(string pIdType) {
            string _name = string.Empty;
            if (pIdType == null) return string.Empty;

            pIdType = pIdType.Trim().ToUpper();
            switch (pIdType) {
                case "HKID":
                    _name = "香港居民身份證";
                    break;

                case "MOID":
                    _name = "澳門居民身份証";
                    break;

                case "CNID":
                    _name = "中國居民身份證";
                    break;

                case "PASSPORT":
                    _name = "護照";
                    break;

                case "PERMIT":
                    _name = "通行證";
                    break;

                default:
                    _name = pIdType;
                    break;
            }

            return _name;
        }

        protected string GetIDTypeEName(string pIdType) {
            string _ename = string.Empty;
            //PASSPORT 護照, PERMIT 通行證, MOID 澳門居民身份証 ,HKID 香港居民身份証, CNID 中國居民身份証
            pIdType = (pIdType == null) ? "" : pIdType.Trim().ToUpper();
            switch (pIdType) {
                case "MOID":
                    _ename = "Macau ID";
                    break;

                case "HKID":
                    _ename = "Hong Kong ID";
                    break;

                case "CNID":
                    _ename = "PRC ID";
                    break;

                case "PASSPORT":
                    _ename = "Passport";
                    break;

                case "PERMIT":
                    _ename = "Permit";
                    break;

                default:
                    _ename = pIdType;
                    break;
            }
            return _ename;
        }

        /// <summary>
        /// Last name姓
        /// </summary>
        protected string GetFamilyName(string pLastName, string pName) {
            string _lastName = pLastName;
            if (string.IsNullOrEmpty(_lastName)) {
                if (!string.IsNullOrEmpty(pName) && pName.Contains(' ')) {
                    string[] _arr = pName.Split(' ');
                    if (_arr.Count() > 0) {
                        _lastName = _arr[0];
                    }
                } else {
                    _lastName = pName;
                }
            }
            return _lastName;
        }

        /// <summary>
        /// First name 名
        /// </summary>
        protected string GetGivenName(string pFirstName, string pName) {
            string _firstName = pFirstName;
            if (string.IsNullOrEmpty(_firstName)) {
                if (!string.IsNullOrEmpty(pName) && pName.Contains(' ')) {
                    int _index = pName.IndexOf(' ');
                    _firstName = pName.Substring(_index + 1, pName.Length - _index - 1);
                }
            }
            return _firstName;
        }

        #endregion for Rove and RoveTran

        #region Export PDF

        protected byte[] ExportPDF(ExcelFile excelFile) {
            string _fileName = __reportName ?? string.Empty + "Report.xlsx";
            MemoryStream ms = new MemoryStream();
            var saveOptions = new PdfSaveOptions();
            saveOptions.SelectionType = SelectionType.EntireFile;
            excelFile.Save(ms, saveOptions);
            return ms.ToArray();

        }


        protected byte[] ExportPDF_ExcelChart(ExcelFile excelFile, string pFolderName) {
            string _fileName = __reportName ?? string.Empty + "Report.xlsx";
            string _FolderPath = AppDomain.CurrentDomain.BaseDirectory + pFolderName + "\\";
            string _time = DateTime.Now.ToString("yyyyMMddhhmmss");
            excelFile.Save(_FolderPath + _time + _fileName);

            string sourcexlsx = _FolderPath + _time + _fileName;
            string targetpdf = (_FolderPath + _time + _fileName).Replace(".xlsx", ".pdf");

            Microsoft.Office.Interop.Excel.Application appExcel;
            appExcel = new Microsoft.Office.Interop.Excel.Application();
            var xlsxDocument = appExcel.Workbooks.Open(sourcexlsx);
            xlsxDocument.ExportAsFixedFormat(XlFixedFormatType.xlTypePDF, targetpdf);
            xlsxDocument.Close();
            appExcel.Quit();


            byte[] bytes = File.ReadAllBytes(targetpdf);
            File.Delete(sourcexlsx);
            File.Delete(targetpdf);

            return bytes;


        }



        protected byte[] ExportPDF(ExcelFile excelFile, byte[] watermarkPic) {
            string _fileName = __reportName ?? string.Empty + "Report.xlsx";
            MemoryStream ms = new MemoryStream();
            var saveOptions = new PdfSaveOptions();
            saveOptions.SelectionType = SelectionType.EntireFile;


            excelFile.Save(ms, saveOptions);


            var img = iTextSharp.text.Image.GetInstance(watermarkPic);
            img.SetAbsolutePosition(0, 500);
            //img.SetAbsolutePosition((iTextSharp.text.PageSize.A4.Width - img.ScaledWidth) / 2, (iTextSharp.text.PageSize.A4.Height - img.ScaledHeight) / 2);

            var img2 = iTextSharp.text.Image.GetInstance(watermarkPic);
            img2.SetAbsolutePosition(0, 200);
            //img2.SetAbsolutePosition((iTextSharp.text.PageSize.A4.Width - img2.ScaledWidth) / 2, (iTextSharp.text.PageSize.A4.Height - img2.ScaledHeight) / 2);

            var img3 = iTextSharp.text.Image.GetInstance(watermarkPic);
            img3.SetAbsolutePosition(0, -100);

            //img3.SetAbsolutePosition((iTextSharp.text.PageSize.A4.Width - img3.ScaledWidth) / 2, (iTextSharp.text.PageSize.A4.Height - img3.ScaledHeight) / 3);


            PdfContentByte waterMark;

            byte[] bytes = ms.ToArray();

            using (MemoryStream stream = new MemoryStream()) {
                PdfReader reader = new PdfReader(bytes);
                using (PdfStamper stamper = new PdfStamper(reader, stream)) {
                    int pages = reader.NumberOfPages;
                    for (int i = 1; i <= pages; i++) {
                        waterMark = stamper.GetOverContent(i);
                        waterMark.AddImage(img);
                        waterMark.AddImage(img2);
                        waterMark.AddImage(img3);
                    }
                }

                ms = stream;
            }


            return ms.ToArray();
        }


        protected byte[] ExportImage(ExcelFile excelFile) {

            string _fileName = __reportName ?? string.Empty + "Report.xlsx";

            byte[] _rtn;
            using (MemoryStream ms = new MemoryStream()) {
                var saveOptions = new PdfSaveOptions();
                saveOptions.SelectionType = SelectionType.EntireFile;
                excelFile.Save(ms, saveOptions);


                ms.Position = 0;

                //GhostscriptRasterizer rasterizer = new GhostscriptRasterizer();


                List<Image> Images = new List<Image>();

                //// string dllFilePath = @"C:\Project\Rollsmary\rollsmary_Master\RollsMary\RollsMary.Core\bin\Debug\gsdll64.dll";

                string dllFilePath = System.AppDomain.CurrentDomain.BaseDirectory + "\\Reference\\gsdll64.dll";

                //rasterizer.Open(ms, new GhostscriptVersionInfo(dllFilePath), true);

                //for (int pageNumber = 1; pageNumber <= rasterizer.PageCount; pageNumber++) {


                //    Image img = rasterizer.GetPage(300, 300, pageNumber);

                //    Images.Add(img);

                //}

                _rtn = MergeImg(Images);
            }



            return _rtn;
        }

        private byte[] MergeImg(List<Image> pImgLst) {

            int ImageWidth = pImgLst[0].Width;
            int ImageHeight = pImgLst[0].Height * pImgLst.Count;

            Bitmap Finalimg = new Bitmap(ImageWidth, ImageHeight);
            Graphics g = Graphics.FromImage(Finalimg);


            int _PointY = 0;

            foreach (var item in pImgLst) {
                g.DrawImage(item, new System.Drawing.Point(0, _PointY));
                _PointY = _PointY + item.Height;
            }

            g.Dispose();

            MemoryStream ms = new MemoryStream();
            Finalimg.Save(ms, ImageFormat.Jpeg);
            Finalimg.Dispose();

            return ms.ToArray();

        }




        protected byte[] ExportPDF(DataDynamics.ActiveReports.Document.Document _document) {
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

        private static byte[] _emptyPDFDocument;

        public byte[] EmptyPDFDocument {
            get {
                if (_emptyPDFDocument == null) {
                    _emptyPDFDocument = ExportPDF(new DataDynamics.ActiveReports.Document.Document());
                }
                return _emptyPDFDocument;
            }
        }

        #endregion Export PDF

        #region ERROR

        protected void PrintNotRecord() {
            //Response.Write(Lang.txtMsgNoRecord);
            // Response.End();
            throw new Exception(Lang.txtMsgNoRecord);
        }

        protected byte[] PrintKioskNotRecord() {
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

        #endregion ERROR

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
            g.DrawImage(b, new System.Drawing.Point(0, 0));
            return returnBitmap;
        }

        ////protected string GetRptTranslatedCode(string pLang, string pFieldName, string pDefaultValue, string pType = "GLOBAL") {
        ////    string _rtn = string.Empty;
        ////    _rtn = pDefaultValue;
        ////    if (__langList.Count() > 0) {
        ////        if (__langList.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && pType == q.wType).Any()) {
        ////            _rtn = __langList.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && pType == q.wType).FirstOrDefault().wValue;
        ////        }
        ////        else if (__langList.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && q.wType == "GLOBAL").Any()) {
        ////            _rtn = __langList.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && q.wType == "GLOBAL").FirstOrDefault().wValue;
        ////        }
        ////    }
        ////    // prevent : char in the db, add in coding
        ////    if (!string.IsNullOrEmpty(_rtn)) {
        ////        _rtn = _rtn.TrimEnd(':', ' ', '：');
        ////    }
        ////    return _rtn;
        ////}
    }
}