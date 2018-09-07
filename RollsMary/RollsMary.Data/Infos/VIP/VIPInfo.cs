using AcsFabric.Data.Helper;
using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.VIPContext;
using RollsMary.Data.RequestModels.VIP;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Data.Linq;
using System.Globalization;
using System.Linq;
using System.Reflection;
using System.Runtime.CompilerServices;
using System.Text.RegularExpressions;
using System.Transactions;
using System.Web;
using System.Windows;
using System.Xml;
using System.Xml.Linq;


namespace RollsMary.Data.Infos.VIP {
    public class VIPInfo {
        private readonly string rmConnectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private readonly string crmConnectionString = RollsMary.Data.Properties.Settings.Default.CRMConnectionString;
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string connectionString_rpt = RollsMary.Data.Properties.Settings.Default.RollsMaryRptConnectionString;
        #region Invoker
        private TResult Invoke<TResult>(string pConnectionString, Func<VIPDataContext, TResult> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            var _result = default(TResult);
            try {
                using (var _dc = new VIPDataContext(pConnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _result = pMethod.Invoke(_dc);

                    pMsg = string.IsNullOrWhiteSpace(pMsg) ? "OK" : pMsg;
                }
            } catch (Exception e) {
                pMsg = e.Message;
                _result = default(TResult);
                AcsUtils.WriteEvtLog($"VIPInfo.{pCallerMemberName}", e);
            }

            return _result;
        }

        private List<TResult> RM_Invoke<TResult>(Func<VIPDataContext, ISingleResult<TResult>> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            return this.Invoke(rmConnectionString, _dc => pMethod.Invoke(_dc)?.ToList(), pRt, ref pMsg, pCallerMemberName);
        }

        private List<TResult> CRM_Invoke<TResult>(Func<VIPDataContext, ISingleResult<TResult>> pMethod, BaseRt pRt, ref string pMsg, [CallerMemberName] string pCallerMemberName = default(string)) {
            return this.Invoke(crmConnectionString, _dc => pMethod.Invoke(_dc)?.ToList(), pRt, ref pMsg, pCallerMemberName);
        }
        #endregion

        #region VIP客戶
        public List<ActionVIPPersonResult> ActionVIPPerson(ActionVIPPersonRt pRt, ref long? pVIPPersonRid, ref int? pErrCode, ref string pMsg) {
            long? _vipPersonRid = 0;
            int? _errCode = 0;
            var _msg = string.Empty;

            XElement pXMLVIPPerson = this.CastToXML(pRt.pVIPPersonLst, "DataSet", "Record");
            XElement pXMLVIPPersonAgent = this.CastToXML(pRt.pVIPPersonShipLst, "DataSet", "Record");

            var _lst = this.CRM_Invoke(_dc => _dc.ActionVIPPerson(
                pXMLVIPPerson,
                pXMLVIPPersonAgent,
                pRt.bActionType,
                pRt.bMainCompNo,
                pRt.bNonceToken,
                ref _vipPersonRid,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pVIPPersonRid = _vipPersonRid;
            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetVIPPersonLstResult> GetVIPPersonLst(GetVIPPersonLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Invoke(_dc => _dc.GetVIPPersonLst(
                XElement.Parse(pRt.pXMLFilter),
                pRt.bLangCd,
                pRt.bPageNum,
                pRt.bPageSize
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetVIPPersonLstByAgentCodeResult> GetVIPPersonLstByAgentCode(GetVIPPersonLstByAgentCodeRt pRt, ref string pMsg) {
            var _lst = this.CRM_Invoke(_dc => _dc.GetVIPPersonLstByAgentCode(
                pRt.pAgentCode,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetVIPPersonShipLstResult> GetVIPPersonShipLst(GetVIPPersonShipLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Invoke(_dc => _dc.GetVIPPersonShipLst(
                pRt.pVIPPersonRid,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetAgentAuthLstForVIPResult> GetAgentAuthLstForVIP(GetAgentAuthLstForVIPRt pRt, ref string pMsg) {
            var _lst = this.CRM_Invoke(_dc => _dc.GetAgentAuthLstForVIP(
                pRt.pAgentCodeIn,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<SetVIPPersonBirthdayResult> SetVIPPersonBirthday(SetVIPPersonBirthdayRt pRt, ref int? pErrCode, ref string pMsg) {
            int? _errCode = 0;
            var _msg = string.Empty;

            XElement pXMLVIPPerson = this.CastToXML(pRt.pVIPPersonLst, "DataSet", "Record");

            var _lst = this.CRM_Invoke(_dc => _dc.SetVIPPersonBirthday(
                pXMLVIPPerson,
                pRt.bActionType,
                pRt.bMainCompNo,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }
        #endregion

        #region VIP客戶生日
        public List<ActionBirthdayResult> ActionBirthday(ActionBirthdayRt pRt, ref long? pBirthdayRid, ref int? pErrCode, ref string pMsg) {
            long? _birthdayRid = 0;
            int? _errCode = 0;
            var _msg = string.Empty;

            XElement pXMLBirthday = this.CastToXML(pRt.pBirthdayLst, "DataSet", "Record");
            XElement pXMLBirthdayGift = this.CastToXML(pRt.pBirthdayGiftLst, "DataSet", "Record");
            XElement pXMLBirthdayGiftImg = this.CastToXML(pRt.pBirthdayGiftImgLst, "DataSet", "Record");

            var _lst = this.CRM_Invoke(_dc => _dc.ActionBirthday(
                pXMLBirthday,
                pXMLBirthdayGift,
                pXMLBirthdayGiftImg,
                pRt.pBirthdayGiftImgLst?.FirstOrDefault()?.wFileData,
                pRt.bMainCompNo,
                pRt.bNonceToken,
                ref _birthdayRid,
                ref _errCode,
                ref _msg
            ), pRt, ref _msg);

            pBirthdayRid = _birthdayRid;
            pErrCode = _errCode;
            pMsg = _msg;

            return _lst;
        }

        public List<GetBirthdayLstResult> GetBirthdayLst(GetBirthdayLstRt pRt, ref string pMsg) {
            var _xmlFilter = XElement.Parse(pRt.pXMLFilter);
            var _birthday = DateTime.Parse(_xmlFilter.Attribute("pBirthday").Value).Date;
            int _year = 0;
            int _month = 0;
            int _day = 0;
            bool _isLeap = false;

            _year = _birthday.Year;
            _month = _birthday.Month;
            _day = _birthday.Day;

            // 新曆生日
            _xmlFilter.SetAttributeValue("pSolarYear", _year);
            _xmlFilter.SetAttributeValue("pSolarMonth", _month);
            _xmlFilter.SetAttributeValue("pSolarDay", _day);

            // 舊曆生日
            this.GetLunarDate(_birthday, out _year, out _month, out _day, out _isLeap);
            _xmlFilter.SetAttributeValue("pLunarYear", _year);
            _xmlFilter.SetAttributeValue("pLunarMonth", _month);
            _xmlFilter.SetAttributeValue("pLunarDay", _day);
            _xmlFilter.SetAttributeValue("pIsLeapMonth", _isLeap ? 'Y' : 'N');

            var _lst = this.CRM_Invoke(_dc => _dc.GetBirthdayLst(
                _xmlFilter,
                pRt.bLangCd,
                pRt.bPageSize,
                pRt.bPageNum
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetBirthdayGiftLstResult> GetBirthdayGiftLst(GetBirthdayGiftLstRt pRt, ref string pMsg) {
            var _lst = this.CRM_Invoke(_dc => _dc.GetBirthdayGiftLst(
                pRt.pBirthdayRid,
                pRt.pBirthday,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetAgentFollowForVIPResult> GetAgentFollowForVIP(GetAgentFollowForVIPRt pRt, ref string pMsg) {
            var _xmlAgentCodeIn = XElement.Parse($"<DataSet>{(pRt.pAgentCodeIn?.Length > 0 ? string.Join("", pRt.pAgentCodeIn.Select(item => $"<Record pAgentCodeIn=\"{item}\"/>")) : null)}</DataSet>");

            var _lst = this.CRM_Invoke(_dc => _dc.GetAgentFollowForVIP(
                _xmlAgentCodeIn,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetBirthdayDailySummaryResult> GetBirthdayDailySummary(GetBirthdayDailySummaryRt pRt, ref string pMsg) {
            var _xmlBirthday = new XElement("DataSet");
            var _xmlFilter = XElement.Parse(pRt.pXMLFilter);
            var _startDate = DateTime.Parse(_xmlFilter.Attribute("pStartDate").Value).Date;
            var _endDate = DateTime.Parse(_xmlFilter.Attribute("pEndDate").Value).Date;
            int _year = 0;
            int _month = 0;
            int _day = 0;
            bool _isLeap = false;

            var _birthdayLst = new List<Tuple<string, DateTime, int, int, int, char>>();

            while (_startDate <= _endDate) {
                _year = _startDate.Year;
                _month = _startDate.Month;
                _day = _startDate.Day;
                _isLeap = false;

                // 新曆生日
                _birthdayLst.Add(new Tuple<string, DateTime, int, int, int, char>("Solar", _startDate, _year, _month, _day, _isLeap ? 'Y' : 'N'));
                // 舊曆生日
                this.GetLunarDate(_startDate, out _year, out _month, out _day, out _isLeap);
                _birthdayLst.Add(new Tuple<string, DateTime, int, int, int, char>("Lunar", _startDate, _year, _month, _day, _isLeap ? 'Y' : 'N'));

                _startDate = _startDate.AddDays(1);
            }

            foreach (var item in _birthdayLst) {
                _xmlBirthday.Add(
                    new XElement("Record",
                        new XAttribute("pCalendarType", item.Item1),
                        new XAttribute("pBirthday", item.Item2),
                        new XAttribute("pYear", item.Item3),
                        new XAttribute("pMonth", item.Item4),
                        new XAttribute("pDay", item.Item5),
                        new XAttribute("pIsLeapMonth", item.Item6)
                    )
                );
            }

            var _lst = this.CRM_Invoke(_dc => _dc.GetBirthdayDailySummary(
                _xmlBirthday,
                _xmlFilter
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetBirthdayMonthSummaryResult> GetBirthdayMonthSummary(GetBirthdayMonthSummaryRt pRt, ref string pMsg) {
            var _xmlBirthday = new XElement("DataSet");
            var _xmlFilter = XElement.Parse(pRt.pXMLFilter);
            var _birthdayYear = int.Parse(_xmlFilter.Attribute("pYear").Value);
            var _birthdayMonth = int.Parse(_xmlFilter.Attribute("pMonth").Value);
            var _startDate = new DateTime(_birthdayYear, _birthdayMonth, 1);
            var _endDate = new DateTime(_birthdayYear, _birthdayMonth, 1).AddMonths(1);
            int _year = 0;
            int _month = 0;
            int _day = 0;
            bool _isLeap = false;

            var _birthdayLst = new List<Tuple<string, DateTime, int, int, int, char>>();

            while (_startDate < _endDate) {
                _year = _startDate.Year;
                _month = _startDate.Month;
                _day = _startDate.Day;
                _isLeap = false;

                // 新曆生日
                _birthdayLst.Add(new Tuple<string, DateTime, int, int, int, char>("Solar", _startDate, _year, _month, _day, _isLeap ? 'Y' : 'N'));
                // 舊曆生日
                this.GetLunarDate(_startDate, out _year, out _month, out _day, out _isLeap);
                _birthdayLst.Add(new Tuple<string, DateTime, int, int, int, char>("Lunar", _startDate, _year, _month, _day, _isLeap ? 'Y' : 'N'));

                _startDate = _startDate.AddDays(1);
            }

            foreach (var item in _birthdayLst) {
                _xmlBirthday.Add(
                    new XElement("Record",
                        new XAttribute("pCalendarType", item.Item1),
                        new XAttribute("pBirthday", item.Item2),
                        new XAttribute("pYear", item.Item3),
                        new XAttribute("pMonth", item.Item4),
                        new XAttribute("pDay", item.Item5),
                        new XAttribute("pIsLeapMonth", item.Item6)
                    )
                );
            }

            var _lst = this.CRM_Invoke(_dc => _dc.GetBirthdayMonthSummary(
                _xmlBirthday,
                _xmlFilter
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetBirthdayDailyLstResult> GetBirthdayDailyLst(GetBirthdayDailyLstRt pRt, ref string pMsg) {
            var _xmlFilter = XElement.Parse(pRt.pXMLFilter);
            var _birthday = DateTime.Parse(_xmlFilter.Attribute("pBirthday").Value).Date;

            int _solarYear = 0;
            int _solarMonth = 0;
            int _solarDay = 0;
            int _lunarYear = 0;
            int _lunarMonth = 0;
            int _lunarDay = 0;
            bool _isLeapMonth = false;

            _solarYear = _birthday.Year;
            _solarMonth = _birthday.Month;
            _solarDay = _birthday.Day;
            this.GetLunarDate(_birthday, out _lunarYear, out _lunarMonth, out _lunarDay, out _isLeapMonth);

            _xmlFilter.SetAttributeValue("pSolarYear", _solarYear);
            _xmlFilter.SetAttributeValue("pSolarMonth", _solarMonth);
            _xmlFilter.SetAttributeValue("pSolarDay", _solarDay);
            _xmlFilter.SetAttributeValue("pLunarYear", _lunarYear);
            _xmlFilter.SetAttributeValue("pLunarMonth", _lunarMonth);
            _xmlFilter.SetAttributeValue("pLunarDay", _lunarDay);
            _xmlFilter.SetAttributeValue("pIsLeapMonth", _isLeapMonth ? 'Y' : 'N');

            var _lst = this.CRM_Invoke(_dc => _dc.GetBirthdayDailyLst(
                _xmlFilter,
                pRt.pLangCd
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region 文檔
        public List<GetDocumentForVIPResult> GetDocumentForVIP(GetDocumentForVIPRt pRt, ref string pMsg) {
            var _lst = this.CRM_Invoke(_dc => _dc.GetDocumentForVIP(
                pRt.pRefRid,
                pRt.pRefTable
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region 生日管理報表
        public byte[] GetBirthdayReport(string bToken) {
            string _msg = "";
            UtilInfo _ui = new UtilInfo();
            byte[] _rtnArr = new byte[0];
            SpreadsheetInfo.SetLicense("E43Z-JVGL-CTRJ-1YHT");
            string _param = _ui.UseAccessToken(bToken, true, ref _msg);

            if (!string.IsNullOrWhiteSpace(_param)) {
                var @params = HttpUtility.ParseQueryString(_param);
                var reportName = @params["pReport"] is string ? @params["pReport"].ToString() : null;
                _rtnArr = this.GetBirthdayReport(reportName, @params);

            }

            return _rtnArr;
        }

        private byte[] GetBirthdayReport(string pReportName, NameValueCollection @params) {
            byte[] _rtnArr = new byte[0];
            Report.IExcelReport report = null;
            switch (pReportName) {
                //生日名單
                case "rBirthdayRpt":
                    report = new Report.BirthdayReport.BirthdayReport(@params);
                    break;
                //禮品卡名單（轉碼少於一億）
                case "rBirthdayRpt002":
                    report = new Report.BirthdayReport.BirthdayReport002(@params);
                    break;
                // 退款表（澳門）
                case "rMFMBirthdayRefundRpt":
                    report = new Report.BirthdayReport.MFMBirthdayRefundReport(@params);
                    break;
                //退款表（馬尼拉）
                case "rMNLBirthdayRefundRpt":
                    report = new Report.BirthdayReport.MNLBirthdayRefundReport(@params);
                    break;
                //批核表（澳門VIP）
                case "rMFMBirthdayApprovalRpt":
                    report = new Report.BirthdayReport.MFMBirthdayApprovalReport(@params);
                    break;
                //批核表（馬尼拉）
                case "rMNLBirthdayApprovalRpt":
                    report = new Report.BirthdayReport.MNLBirthdayApprovalReport(@params);
                    break;
                //批核表（星級及玩家）
                case "rStarBirthdayApprovalRpt":
                    report = new Report.BirthdayReport.StarBirthdayApprovalReport(@params);
                    break;
                default:
                    break;
            }

            if (report != null) {
                _rtnArr = report.ExportExcelReport();
            }

            return _rtnArr;
        }

        public List<GetRptBirthdayResult> GetRptBirthday(GetRptBirthdayRt pRt, ref string pMsg) {
            var _xmlBirthday = new XElement("DataSet");
            var _xmlFilter = XElement.Parse(pRt.pXMLFilter);
            var _birthdayYear = int.Parse(_xmlFilter.Attribute("pYear").Value);
            var _birthdayMonth = int.Parse(_xmlFilter.Attribute("pMonth").Value);
            var _startDate = new DateTime(_birthdayYear, _birthdayMonth, 1);
            var _endDate = new DateTime(_birthdayYear, _birthdayMonth, 1).AddMonths(1);
            int _year = 0;
            int _month = 0;
            int _day = 0;
            bool _isLeap = false;

            var _birthdayLst = new List<Tuple<string, DateTime, int, int, int, char>>();

            while (_startDate < _endDate) {
                _year = _startDate.Year;
                _month = _startDate.Month;
                _day = _startDate.Day;
                _isLeap = false;

                // 新曆生日
                _birthdayLst.Add(new Tuple<string, DateTime, int, int, int, char>("Solar", _startDate, _year, _month, _day, _isLeap ? 'Y' : 'N'));
                // 舊曆生日
                this.GetLunarDate(_startDate, out _year, out _month, out _day, out _isLeap);
                _birthdayLst.Add(new Tuple<string, DateTime, int, int, int, char>("Lunar", _startDate, _year, _month, _day, _isLeap ? 'Y' : 'N'));

                _startDate = _startDate.AddDays(1);
            }

            foreach (var item in _birthdayLst) {
                _xmlBirthday.Add(
                    new XElement("Record",
                        new XAttribute("pCalendarType", item.Item1),
                        new XAttribute("pBirthday", item.Item2),
                        new XAttribute("pYear", item.Item3),
                        new XAttribute("pMonth", item.Item4),
                        new XAttribute("pDay", item.Item5),
                        new XAttribute("pIsLeapMonth", item.Item6)
                    )
                );
            }

            var _lst = this.CRM_Invoke(_dc => _dc.GetRptBirthday(
                _xmlBirthday,
                _xmlFilter,
                pRt.pContactWay,
                "zh-TW"
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetRptBirthdayRefundResult> GetRptBirthdayRefund(GetRptBirthdayRefundRt pRt, ref string pMsg) {
            var _xmlBirthday = new XElement("DataSet");
            var _xmlFilter = XElement.Parse(pRt.pXMLFilter);
            var _birthdayYear = int.Parse(_xmlFilter.Attribute("pYear").Value);
            var _birthdayMonth = int.Parse(_xmlFilter.Attribute("pMonth").Value);
            var _startDate = new DateTime(_birthdayYear, _birthdayMonth, 1);
            var _endDate = new DateTime(_birthdayYear, _birthdayMonth, 1).AddMonths(1);
            int _year = 0;
            int _month = 0;
            int _day = 0;
            bool _isLeap = false;

            var _birthdayLst = new List<Tuple<string, DateTime, int, int, int, char>>();

            while (_startDate < _endDate) {
                _year = _startDate.Year;
                _month = _startDate.Month;
                _day = _startDate.Day;
                _isLeap = false;

                // 新曆生日
                _birthdayLst.Add(new Tuple<string, DateTime, int, int, int, char>("Solar", _startDate, _year, _month, _day, _isLeap ? 'Y' : 'N'));
                // 舊曆生日
                this.GetLunarDate(_startDate, out _year, out _month, out _day, out _isLeap);
                _birthdayLst.Add(new Tuple<string, DateTime, int, int, int, char>("Lunar", _startDate, _year, _month, _day, _isLeap ? 'Y' : 'N'));

                _startDate = _startDate.AddDays(1);
            }

            foreach (var item in _birthdayLst) {
                _xmlBirthday.Add(
                    new XElement("Record",
                        new XAttribute("pCalendarType", item.Item1),
                        new XAttribute("pBirthday", item.Item2),
                        new XAttribute("pYear", item.Item3),
                        new XAttribute("pMonth", item.Item4),
                        new XAttribute("pDay", item.Item5),
                        new XAttribute("pIsLeapMonth", item.Item6)
                    )
                );
            }

            var _lst = this.CRM_Invoke(_dc => _dc.GetRptBirthdayRefund(
                _xmlBirthday,
                _xmlFilter,
                "zh-TW"
            ), pRt, ref pMsg);

            return _lst;
        }

        public List<GetRptBirthdayApprovalResult> GetRptBirthdayApproval(GetRptBirthdayApprovalRt pRt, ref string pMsg) {
            var _xmlBirthday = new XElement("DataSet");
            var _xmlFilter = XElement.Parse(pRt.pXMLFilter);
            var _birthdayYear = int.Parse(_xmlFilter.Attribute("pYear").Value);
            var _birthdayMonth = int.Parse(_xmlFilter.Attribute("pMonth").Value);
            var _startDate = new DateTime(_birthdayYear, _birthdayMonth, 1);
            var _endDate = new DateTime(_birthdayYear, _birthdayMonth, 1).AddMonths(1);
            int _year = 0;
            int _month = 0;
            int _day = 0;
            bool _isLeap = false;

            var _birthdayLst = new List<Tuple<string, DateTime, int, int, int, char>>();

            while (_startDate < _endDate) {
                _year = _startDate.Year;
                _month = _startDate.Month;
                _day = _startDate.Day;
                _isLeap = false;

                // 新曆生日
                _birthdayLst.Add(new Tuple<string, DateTime, int, int, int, char>("Solar", _startDate, _year, _month, _day, _isLeap ? 'Y' : 'N'));
                // 舊曆生日
                this.GetLunarDate(_startDate, out _year, out _month, out _day, out _isLeap);
                _birthdayLst.Add(new Tuple<string, DateTime, int, int, int, char>("Lunar", _startDate, _year, _month, _day, _isLeap ? 'Y' : 'N'));

                _startDate = _startDate.AddDays(1);
            }

            foreach (var item in _birthdayLst) {
                _xmlBirthday.Add(
                    new XElement("Record",
                        new XAttribute("pCalendarType", item.Item1),
                        new XAttribute("pBirthday", item.Item2),
                        new XAttribute("pYear", item.Item3),
                        new XAttribute("pMonth", item.Item4),
                        new XAttribute("pDay", item.Item5),
                        new XAttribute("pIsLeapMonth", item.Item6)
                    )
                );
            }

            var _lst = this.CRM_Invoke(_dc => _dc.GetRptBirthdayApproval(
                _xmlBirthday,
                _xmlFilter,
                "zh-TW"
            ), pRt, ref pMsg);

            return _lst;
        }
        #endregion

        #region Private XML Method
        private XElement CastToXML<T>(T pResult, string pRootName, string pNodeName) where T : class {
            XElement _xml = null;

            if (pResult != null) {
                var _doc = new XmlDocument();
                var _node = _doc.CreateElement(pRootName);
                _doc.AppendChild(_node);

                Set_SubAttribute(pResult, pNodeName, _doc, _node);

                _xml = XElement.Parse(_doc.InnerXml);
            }

            return _xml;
        }

        private XElement CastToXML<T>(List<T> pResultLst, string pRootName, string pNodeName) where T : class {
            XElement _xml = null;

            if (pResultLst?.Count > 0) {
                var _doc = new XmlDocument();
                var _node = _doc.CreateElement(pRootName);
                _doc.AppendChild(_node);

                Set_SubAttribute(pResultLst, pNodeName, _doc, _node);

                _xml = XElement.Parse(_doc.InnerXml);
            }

            return _xml;
        }

        private void Set_SubAttribute<T>(T pResult, string pElementName, XmlDocument _doc, XmlNode _rootNode) where T : class {
            var _tp = typeof(T).GetProperties().Where(prop => prop.CanWrite);

            XmlNode _recNode = _doc.CreateElement(pElementName);
            foreach (var _fld in _tp) {
                if (_fld.GetValue(pResult, null) != null) {
                    _recNode.Attributes.Append(Get_Attribute(_doc, pResult, _fld));
                }
            }
            _rootNode.AppendChild(_recNode);
        }

        private void Set_SubAttribute<T>(List<T> pResultLst, string pElementName, XmlDocument _doc, XmlNode _rootNode) where T : class {
            var _tp = typeof(T).GetProperties().Where(prop => prop.CanWrite);

            foreach (var pResult in pResultLst) {
                XmlNode _recNode = _doc.CreateElement(pElementName);
                foreach (var _fld in _tp) {
                    if (_fld.GetValue(pResult, null) != null) {
                        _recNode.Attributes.Append(Get_Attribute(_doc, pResult, _fld));
                    }
                }
                _rootNode.AppendChild(_recNode);
            }
        }

        private XmlAttribute Get_Attribute<T>(XmlDocument _doc, T pResult, PropertyInfo prop) {
            XmlAttribute _attribute = _doc.CreateAttribute(prop.Name);
            var _value = prop.GetValue(pResult, null);

            if (_value is DateTime)
                _attribute.Value = ((DateTime)_value).ToString(ConstantString.STR_DATETIME_LONG);
            else if (_value is byte[])
                _attribute.Value = (_value as byte[] == null) ? null : Convert.ToBase64String(_value as Byte[]);
            else if (_value is char)
                _attribute.Value = Regex.IsMatch(_value.ToString(), "[0-9A-Za-z]") ? _value.ToString() : null;
            else if (_value is Binary)
                _attribute.Value = string.Empty;
            else
                _attribute.Value = _value.ToString();

            return _attribute;
        }
        #endregion

        #region Private Method
        private bool GetLunarDate(DateTime datetime, out int year, out int month, out int day, out bool isleap) {
            year = 0;
            month = 0;
            day = 0;
            isleap = false;
            var _chineseCalendar = new ChineseLunisolarCalendar();

            if (datetime >= _chineseCalendar.MinSupportedDateTime && datetime <= _chineseCalendar.MaxSupportedDateTime) {
                year = _chineseCalendar.GetYear(datetime);
                month = _chineseCalendar.GetMonth(datetime);
                day = _chineseCalendar.GetDayOfMonth(datetime);
                int _leapMonth = _chineseCalendar.GetLeapMonth(year);

                if (_leapMonth > 0) {
                    if (_leapMonth == month) {
                        isleap = true;
                        month--;
                    } else if (month > _leapMonth) {
                        month--;
                    }
                }

                return true;
            }

            return false;
        }
        #endregion
        public List<GetTipsTranFilterResult> GetTipsTranFilter(GetTipsTranFilterRt pRt, ref string pMsg) {
            List<GetTipsTranFilterResult> _rtnList = new List<GetTipsTranFilterResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTipsTranFilter(pRt.wYearMth, pRt.wRefNo, pRt.wRegion, pRt.wTipsTranUsrID, pRt.wTipsTranAgentID, pRt.wStatus, pRt.bPageNum, pRt.bPageSize).ToList();

                    foreach (GetTipsTranFilterResult rtnData in _rtnList) {
                        rtnData.wVisibleToolTipsAgentLst = Visibility.Collapsed;
                        rtnData.wVisibleToolTipsUsrLst = Visibility.Collapsed;

                        // rtnData.wStatus_display = TipsTranOptLst.OptionsAll.Where(a => a.Key == rtnData.wStatus).Select(a => a.Title).FirstOrDefault();
                        //  rtnData.wPaymentMethod_display = PaymentMethodOptLst.OptionsAll.Where(a => a.Key == rtnData.wPaymentMethod).Select(a => a.Title).FirstOrDefault();



                        //handle agent list
                        if (!string.IsNullOrEmpty(rtnData.wAgentLst)) {
                            List<string> AgentLst = rtnData.wAgentLst.Split(',').ToList();
                            rtnData.wAgentLstData = new List<GetTipsTranFilterAgentLst>();
                            rtnData.wAgentLst_Display = new List<string>();
                            rtnData.wAgentLst_Display_ToolTips_Count = AgentLst.Count - 1;

                            foreach (string agentCodeIn in AgentLst) {
                                GetAgent_ByKeyResult agentdata = _dc.GetAgent_ByKey(agentCodeIn).FirstOrDefault();
                                if (agentdata != null) {
                                    rtnData.wAgentLstData.Add(new GetTipsTranFilterAgentLst() {
                                        wAgentCodeIn = agentdata.wAgentCodeIn,
                                        wAgentCode = agentdata.wAgentCode,
                                        wCName = agentdata.wCName
                                    });

                                    rtnData.wAgentLst_Display.Add(agentdata.wAgentCode + " | " + agentdata.wCName);
                                }
                            }
                            if (rtnData.wAgentLst_Display.Count() > 1) {
                                foreach (string AgentLstString in rtnData.wAgentLst_Display.Skip(1)) {
                                    rtnData.wAgentLst_Display_ToolTips += AgentLstString + Environment.NewLine;
                                }
                                rtnData.wVisibleToolTipsAgentLst = Visibility.Visible;
                            } else rtnData.wVisibleToolTipsAgentLst = Visibility.Collapsed;
                        }

                        //handle user list
                        if (!string.IsNullOrEmpty(rtnData.wUserLst)) {
                            List<string> usrLst = rtnData.wUserLst.Split(',').ToList();
                            rtnData.wUsrLstData = new List<GetTipsTranFilterUsrLst>();
                            rtnData.wUsrLst_Display = new List<string>();
                            rtnData.wUsrLst_Display_ToolTips_Count = usrLst.Count - 1;

                            foreach (string usrRowID in usrLst) {
                                GetUsr_ByRowIDResult usrData = _dc.GetUsr_ByRowID(Int32.Parse(usrRowID)).FirstOrDefault();
                                if (usrData != null) {
                                    rtnData.wUsrLstData.Add(new GetTipsTranFilterUsrLst() {
                                        wRowID = usrData.RowID,
                                        wTitle = usrData.wTitle,
                                        wCName = usrData.wCName
                                    });
                                    rtnData.wUsrLst_Display.Add(usrData.wCName + " | " + usrData.wTitle);
                                }
                            }
                            if (rtnData.wUsrLst_Display.Count() > 1) {
                                foreach (string UsrLstString in rtnData.wUsrLst_Display.Skip(1)) {
                                    rtnData.wUsrLst_Display_ToolTips += UsrLstString + Environment.NewLine;
                                }
                                rtnData.wVisibleToolTipsUsrLst = Visibility.Visible;
                            } else rtnData.wVisibleToolTipsUsrLst = Visibility.Collapsed;
                        }
                    }

                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTipsTranFilter", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgent_ByKeyResult> GetAgent_ByKey(GetAgent_ByKeyRt pRt, ref string pMsg) {
            List<GetAgent_ByKeyResult> _rtnList = new List<GetAgent_ByKeyResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgent_ByKey", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetUsr_ByRowIDResult> GetUsr_ByRowID(GetUsr_ByRowIDRt pRt, ref string pMsg) {
            List<GetUsr_ByRowIDResult> _rtnList = new List<GetUsr_ByRowIDResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetUsr_ByRowID(pRt.pRowID).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUsr_ByRowID", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public SetTipsTranResult SetTipsTran(SetTipsTranRt pRt, bool DepositMode, ref string pMsg) {

            List<SetTipsTranResult> _rtnList = new List<SetTipsTranResult>();

            SetTipsTranResult _rtn_TipsTran = null;
            SetTipsTranDtlResult _rtn_TipsTranDtl = null;
            XElement pXML = null;
            string _pXMLStr = "";
            char InsertUpdate_Mode = 'I';
            int? errorCode = 0;
            string errorMsg = "";

            try {
                List<GetTipsTranResult> TipsTranLst = new List<GetTipsTranResult>();

                //agentList
                List<GetTipsTranDtlResult> AgentList = new List<GetTipsTranDtlResult>();
                foreach (AgentLstDataModel AgentCodeIn in pRt.pAgentList) {
                    GetTipsTranDtlResult TipsTranDtl = new GetTipsTranDtlResult() {
                        RowID = 0,
                        // wTipsTranRowID = pRt.pRowID,
                        wType = "AGENT",
                        wAgentCodeIn = AgentCodeIn.wAgentCodeIn.ToString(),
                    };
                    AgentList.Add(TipsTranDtl);
                }

                //Staff List
                List<GetTipsTranDtlResult> StaffList = new List<GetTipsTranDtlResult>();
                foreach (StaffLstDataModel StaffAgentCodeIn in pRt.pStaffList) {
                    GetTipsTranDtlResult TipsTranDtl = new GetTipsTranDtlResult() {
                        RowID = 0,
                        // wTipsTranRowID = pRt.pRowID,
                        wType = "STAFF",
                        wUsrRID = StaffAgentCodeIn.wUsrID
                    };
                    StaffList.Add(TipsTranDtl);
                }

                using (TransactionScope trans = new TransactionScope()) {
                    using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                        if (pRt.pRowID != null) {
                            //update
                            InsertUpdate_Mode = 'U';

                            //update data
                            GetTipsTranResult TipsTran = _dc.GetTipsTran(pRt.pRowID, 0, null, null, 'A').FirstOrDefault();

                            if (TipsTran == null) {
                                throw new Exception("Row ID not found");
                            }


                            TipsTran.wRegion = pRt.pLocation;
                            TipsTran.wCurrCode_Org = pRt.pCurrencyCode;
                            TipsTran.wAmount_Org = pRt.pAmount;
                            TipsTran.wPayMethod = pRt.pPaymentMethod;
                            TipsTran.wRemark_Org = pRt.pManagerRemark;
                            TipsTran.wUpdBy = pRt.pUpdUsrId;
                            TipsTran.wUpdDt = DateTime.Now;
                            TipsTran.wStatus = pRt.pStatus;
                            if (DepositMode) {
                                TipsTran.wRefNo = pRt.pRefInvoiceNo;
                                TipsTran.wCurrCode = pRt.pRefCurrencyCode;
                                TipsTran.wAmount = pRt.pRefAmount;
                                TipsTran.wRemark = pRt.pDepositorRemark;
                                TipsTran.wTranDateTime = DateTime.Now;
                                TipsTran.wTranBy = pRt.pDepositorUsrId;
                                TipsTran.wUpdBy = pRt.pUpdUsrId;
                                TipsTran.wUpdDt = DateTime.Now;
                                TipsTran.wStatus = pRt.pStatus;
                            }

                            //Update TipsTran table
                            TipsTranLst.Add(TipsTran);
                            _pXMLStr = Transform.ToXML(TipsTranLst).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);
                            _rtn_TipsTran = _dc.SetTipsTran(pXML, InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();
                            if (errorCode != 0) throw new Exception(errorMsg);

                            //Update TipsTranDtl table -  Agent
                            if (AgentList != null) {
                                if (AgentList.Count > 0) {
                                    foreach (GetTipsTranDtlResult agent in AgentList) {
                                        agent.wTipsTranRowID = pRt.pRowID;
                                    }
                                    _pXMLStr = Transform.ToXML(AgentList).InnerXml;
                                    pXML = XElement.Parse(_pXMLStr);
                                    _rtn_TipsTranDtl = _dc.SetTipsTranDtl(pXML, InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();
                                } else {
                                    //clear agent list
                                    AgentList.Add(new GetTipsTranDtlResult() {
                                        wTipsTranRowID = pRt.pRowID
                                    });
                                    _pXMLStr = Transform.ToXML(AgentList).InnerXml;
                                    pXML = XElement.Parse(_pXMLStr);
                                    _rtn_TipsTranDtl = _dc.SetTipsTranDtl(pXML, 'D', ref errorCode, ref errorMsg).FirstOrDefault();
                                }
                                if (errorCode != 0) throw new Exception(errorMsg);
                            }

                            //Update TipsTranDtl table -  Staff
                            if (StaffList != null) {
                                if (StaffList.Count > 0) {
                                    foreach (GetTipsTranDtlResult staff in StaffList) {
                                        staff.wTipsTranRowID = pRt.pRowID;
                                    }
                                    _pXMLStr = Transform.ToXML(StaffList).InnerXml;
                                    pXML = XElement.Parse(_pXMLStr);
                                    _rtn_TipsTranDtl = _dc.SetTipsTranDtl(pXML, InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();
                                } else {
                                    StaffList.Add(new GetTipsTranDtlResult() {
                                        wTipsTranRowID = pRt.pRowID
                                    });
                                    _pXMLStr = Transform.ToXML(StaffList).InnerXml;
                                    pXML = XElement.Parse(_pXMLStr);
                                    _rtn_TipsTranDtl = _dc.SetTipsTranDtl(pXML, 'D', ref errorCode, ref errorMsg).FirstOrDefault();
                                }
                                if (errorCode != 0) throw new Exception(errorMsg);
                            }
                            // _rp.wResult.wRowid = _rtn_TipsTran.RowID.GetValueOrDefault();
                            trans.Complete();
                            return _rtn_TipsTran;
                        } else {
                            //insert
                            InsertUpdate_Mode = 'I';

                            //insert data
                            GetTipsTranResult TipsTran = new GetTipsTranResult() {
                                RowID = 0,
                                wRegion = pRt.pLocation,
                                wCompNo = 0, //no use empty
                                wCageCodeIn = "", //no use empty
                                wDate = DateTime.Now,
                                wShift = ' ', //no use empty
                                wCurDateTime = DateTime.Now,
                                wCrtBy = pRt.pManagerUsrId,
                                wCurrCode_Org = pRt.pCurrencyCode,
                                wAmount_Org = pRt.pAmount,
                                wPayMethod = pRt.pPaymentMethod,
                                wRemark_Org = pRt.pManagerRemark,
                                wRefNo = string.Empty,
                                wCurrCode = string.Empty,
                                wAmount = 0,
                                wRemark = string.Empty,
                                wTranDateTime = null,
                                wTranBy = null,
                                wUpdBy = pRt.pUpdUsrId,
                                wUpdDt = DateTime.Now,
                                wStatus = pRt.pStatus
                            };

                            //insert TipsTran table
                            TipsTranLst.Add(TipsTran);
                            _pXMLStr = Transform.ToXML(TipsTranLst).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);
                            _rtn_TipsTran = _dc.SetTipsTran(pXML, InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();
                            if (errorCode != 0) throw new Exception(errorMsg);

                            //agentList
                            if (AgentList != null) {
                                foreach (GetTipsTranDtlResult agent in AgentList) {
                                    agent.wTipsTranRowID = _rtn_TipsTran.RowID;
                                }
                                _pXMLStr = Transform.ToXML(AgentList).InnerXml;
                                pXML = XElement.Parse(_pXMLStr);
                                _rtn_TipsTranDtl = _dc.SetTipsTranDtl(pXML, InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();
                                if (errorCode != 0) throw new Exception(errorMsg);
                            }

                            //Staff List
                            if (StaffList != null) {
                                foreach (GetTipsTranDtlResult staff in StaffList) {
                                    staff.wTipsTranRowID = _rtn_TipsTran.RowID;
                                }
                                _pXMLStr = Transform.ToXML(StaffList).InnerXml;
                                pXML = XElement.Parse(_pXMLStr);
                                _rtn_TipsTranDtl = _dc.SetTipsTranDtl(pXML, InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();
                                if (errorCode != 0) throw new Exception(errorMsg);
                            }

                            // _rp.wResult.wRowid = _rtn_TipsTran.RowID.GetValueOrDefault();
                            trans.Complete();
                            return _rtn_TipsTran;
                        }
                    }
                }
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetTipsTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetVIPRollTranInTouchResult GetVIPRollTranInTouch(GetVIPRollTranInTouchRt pRt, ref string pMsg) {
            //search by RowID
            GetVIPRollTranInTouchResult _rtn = new GetVIPRollTranInTouchResult();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetVIPRollTranInTouch(pRt.pRowID).FirstOrDefault();
                    pMsg = "OK";
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVIPRollTranInTouch", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<GetVIPInTouchAgentIdentityResult> GetVIPInTouchAgentIdentity(GetVIPInTouchAgentIdentityRt pRt, ref string pMsg) {
            List<GetVIPInTouchAgentIdentityResult> _rtn = new List<GetVIPInTouchAgentIdentityResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetVIPInTouchAgentIdentity(pRt.pRowID, pRt.pTableRID, pRt.pTableName).ToList();
                    pMsg = "OK";
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVIPInTouchAgentIdentity", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVIPServiceStaffResult> GetVIPServiceStaff(GetVIPServiceStaffRt pRt, ref string pMsg) {
            List<GetVIPServiceStaffResult> _rtn = new List<GetVIPServiceStaffResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetVIPServiceStaff(pRt.pRowID, pRt.pTableRID, pRt.pTableName).ToList();
                    pMsg = "OK";
                }
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVIPServiceStaff", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //public SetVIPRollTranInTouchResult SetVIPRollTranInTouch(SetVIPRollTranInTouchRt pRt, ref string pMsg) {
        //    SetVIPRollTranInTouchResult _rtn = new SetVIPRollTranInTouchResult();
        //    XElement pXML = null;
        //    XElement pStaffXML = null;
        //    XElement pAgentXML = null;

        //    string _pXMLStr = "";

        //    int? errorCode = 0;
        //    string errorMsg = "";

        //    try {
        //        using (TransactionScope scope = new TransactionScope())
        //        using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {

        //            _pXMLStr = Transform.ToXML(pRt.RollTranInTouchData).InnerXml;
        //            pXML = XElement.Parse(_pXMLStr);


        //            SetVIPRollTranInTouchResult _rtn_Intouch = _dc.SetVIPRollTranInTouch(pXML, pRt.InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();

        //            if (errorCode != 0) throw new Exception(errorMsg);

        //            if (pRt.InsertUpdate_Mode == 'I') {
        //                long InTouchRowID = _rtn_Intouch.RowID.GetValueOrDefault();
        //                foreach (GetVIPServiceStaffResult data in pRt.StaffData) {
        //                    data.wTableRid = InTouchRowID;
        //                }
        //                foreach (GetVIPInTouchAgentIdentityResult data in pRt.AgentIdentityData) {
        //                    data.wTableRid = InTouchRowID;
        //                }
        //            }

        //            _pXMLStr = Transform.ToXML(pRt.AgentIdentityData).InnerXml;
        //            pAgentXML = XElement.Parse(_pXMLStr);

        //            _pXMLStr = Transform.ToXML(pRt.StaffData).InnerXml;
        //            pStaffXML = XElement.Parse(_pXMLStr);


        //            SetVIPInTouchAgentIdentityResult _rtn_AgentIdentity = _dc.SetVIPInTouchAgentIdentity(pAgentXML, pRt.InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();
        //            if (errorCode != 0) throw new Exception(errorMsg);
        //            SetVIPServiceStaffResult _rtn_Staff = _dc.SetVIPServiceStaff(pStaffXML, pRt.InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();
        //            if (errorCode != 0) throw new Exception(errorMsg);

        //            scope.Complete();
        //            return _rtn_Intouch;
        //        }

        //    } catch (System.Exception _ex) {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("SetVIPRollTranInTouch", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}

        public SetVIPRollTranInTouchRecordResult SetVIPRollTranInTouch(SetVIPRollTranInTouchRt pRt, ref string pMsg) {
            SetVIPRollTranInTouchRecordResult _rtn = new SetVIPRollTranInTouchRecordResult();
            XElement pXML = null;
            XElement pStaffXML = null;
            XElement pAgentXML = null;

            string _pXMLStr = "";

            int? errorCode = 0;
            string errorMsg = "";


            int pCompNo = pRt.CompNo;

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {

                    _pXMLStr = Transform.ToXML(pRt.RollTranInTouchData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _pXMLStr = Transform.ToXML(pRt.AgentIdentityData).InnerXml;
                    pAgentXML = XElement.Parse(_pXMLStr);

                    _pXMLStr = Transform.ToXML(pRt.StaffData).InnerXml;
                    pStaffXML = XElement.Parse(_pXMLStr);

                    _rtn = _dc.SetVIPRollTranInTouchRecord(pXML, pAgentXML, pStaffXML, pCompNo, pRt.InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();

                    return _rtn;
                }

            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetVIPRollTranInTouch", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVIPServiceListResult> GetVIPServiceList(GetVIPServiceListRt pRt, ref string pMsg) {
            List<GetVIPServiceListResult> _rtnList = new List<GetVIPServiceListResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVIPServiceList(pRt.pRowID, pRt.pFromDate, pRt.pToDate, pRt.pAgentCodeIn,
                        pRt.pUsrId, pRt.pStatus).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVIPServiceList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVIPServiceStaffListResult> GetVIPServiceStaffList(GetVIPServiceStaffListRt pRt, ref string pMsg) {
            List<GetVIPServiceStaffListResult> _rtnList = new List<GetVIPServiceStaffListResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVIPServiceStaffList(pRt.pTableRowId, pRt.pTableName).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVIPServiceStaffList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVIPRollTranResult> GetVIPRollTran(GetVIPRollTranRt pRt, ref string pMsg) {
            List<GetVIPRollTranResult> _rtnList = new List<GetVIPRollTranResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVIPRollTran(pRt.pAgendCodeIn, pRt.pPageNum, pRt.pPageSize).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVIPRollTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVIPServiceDtlResult> GetVIPServiceDtl(GetVIPServiceDtlRt pRt, ref string pMsg) {
            List<GetVIPServiceDtlResult> _rtnList = new List<GetVIPServiceDtlResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVIPServiceDtl(pRt.pRowID, pRt.pVIPServiceRid, pRt.pStatus).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVIPServiceDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetVIPServiceDtlByLstFilterResult> GetVIPServiceDtlByLstFilter(GetVIPServiceListRt pRt, ref string pMsg) {
            List<GetVIPServiceDtlByLstFilterResult> _rtnList = new List<GetVIPServiceDtlByLstFilterResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVIPServiceDtlByLstFilter(pRt.pRowID, pRt.pFromDate, pRt.pToDate, pRt.pAgentCodeIn, pRt.pUsrId).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVIPServiceDtlByLstFilter", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVIPServiceResult> GetVIPService(GetVIPServiceRt pRt, ref string pMsg) {
            List<GetVIPServiceResult> _rtnList = new List<GetVIPServiceResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVIPService(pRt.pRowID).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVIPService", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public SUNVIP_SetVIPServiceRecordResult SUNVIP_SetVIPServiceRecord(SUNVIP_SetVIPServiceRecordRt pRt, ref string pMsg) {
            SUNVIP_SetVIPServiceRecordResult _rtn = new SUNVIP_SetVIPServiceRecordResult();
            XElement pXML = null;
            XElement pXMLDtl = null;
            XElement pStaffXML = null;
            XElement pAgentXML = null;

            string _pXMLStr = "";

            int? errorCode = 0;
            string errorMsg = "";


            int pCompNo = pRt.CompNo;

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {

                    _pXMLStr = Transform.ToXML(pRt.GetVIPServiceData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _pXMLStr = Transform.ToXML(pRt.GetVIPServiceDtlData).InnerXml;
                    pXMLDtl = XElement.Parse(_pXMLStr);

                    _pXMLStr = Transform.ToXML(pRt.AgentIdentityData).InnerXml;
                    pAgentXML = XElement.Parse(_pXMLStr);

                    _pXMLStr = Transform.ToXML(pRt.StaffData).InnerXml;
                    pStaffXML = XElement.Parse(_pXMLStr);

                    _rtn = _dc.SUNVIP_SetVIPServiceRecord(pXML, pXMLDtl, pAgentXML, pStaffXML, pCompNo, pRt.InsertUpdate_Mode, ref errorCode, ref errorMsg).FirstOrDefault();

                    return _rtn;
                }

            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNVIP_SetVIPServiceRecord", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRollTranInTouchLstResult> GetRollTranInTouchLst(GetRollTranInTouchLstRt pRt, ref string pMsg) {
            List<GetRollTranInTouchLstResult> _rtnList = new List<GetRollTranInTouchLstResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollTranInTouchLst(pRt.pCompNo, pRt.pAgentCodeIn, pRt.pInDate, pRt.pStatus).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollTranInTouchLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRollTranInTouchLst_HistoryResult> GetRollTranInTouchLst_History(GetRollTranInTouchLst_HistoryRt pRt, ref string pMsg) {
            List<GetRollTranInTouchLst_HistoryResult> _rtnList = new List<GetRollTranInTouchLst_HistoryResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRollTranInTouchLst_History(pRt.pRollTranNo).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRollTranInTouchLst_History", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVIPRealTimeWorkRecordListResult> GetVIPRealTimeWorkRecordList(GetVIPRealTimeWorkRecordListRt pRt, ref string pMsg) {
            List<GetVIPRealTimeWorkRecordListResult> _rtnList = new List<GetVIPRealTimeWorkRecordListResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVIPRealTimeWorkRecordList(pRt.pFromDate, pRt.pToDate, pRt.pUsrRid, pRt.pTeamRid).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVIPRealTimeWorkRecordList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetVIPServiceAgentListResult> GetVIPServiceAgentList(GetVIPServiceStaffListRt pRt, ref string pMsg) {
            List<GetVIPServiceAgentListResult> _rtnList = new List<GetVIPServiceAgentListResult>();

            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetVIPServiceAgentList(pRt.pTableRowId, pRt.pTableName).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetVIPServiceAgentList", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public SUNVIP_SetVIPRealTimeWorkRecordResult SUNVIP_SetVIPRealTimeWorkRecord(SUNVIP_SetVIPRealTimeWorkRecordRt pRt, ref string pMsg) {
            SUNVIP_SetVIPRealTimeWorkRecordResult _rtn = new SUNVIP_SetVIPRealTimeWorkRecordResult();
            XElement pXML = null;
            XElement pXMLDtl = null;
            XElement pStaffXML = null;
            XElement pAgentXML = null;

            string _pXMLStr = "";

            int? errorCode = 0;
            string errorMsg = "";




            try {
                using (VIPDataContext _dc = new VIPDataContext(connectionString_rpt)) {

                    _pXMLStr = Transform.ToXML(pRt.GetVIPServiceData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _pXMLStr = Transform.ToXML(pRt.GetVIPServiceDtlData).InnerXml;
                    pXMLDtl = XElement.Parse(_pXMLStr);

                    _pXMLStr = Transform.ToXML(pRt.AgentData).InnerXml;
                    pAgentXML = XElement.Parse(_pXMLStr);

                    _pXMLStr = Transform.ToXML(pRt.StaffData).InnerXml;
                    pStaffXML = XElement.Parse(_pXMLStr);

                    _rtn = _dc.SUNVIP_SetVIPRealTimeWorkRecord(pXML, pXMLDtl, pStaffXML, pAgentXML, pRt.pActionType, ref errorCode, ref errorMsg).FirstOrDefault();

                    return _rtn;
                }

            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNVIP_SetVIPRealTimeWorkRecord", _ex);
                throw new Exception(_ex.Message);
            }
        }




    }
}