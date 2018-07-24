using GemBox.Spreadsheet;
using RollsMary.Data.DataContext;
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
using System.Web;
using System.Xml;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.VIP {
    public class VIPInfo {
        private readonly string rmConnectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private readonly string crmConnectionString = RollsMary.Data.Properties.Settings.Default.CRMConnectionString;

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

        #region 生日管理報表
        public byte[] GetExcelReport(string bToken) {
            string _msg = "";
            UtilInfo _ui = new UtilInfo();
            byte[] _rtnArr = new byte[0];
            SpreadsheetInfo.SetLicense("E43Z-JVGL-CTRJ-1YHT");
            string _param = _ui.UseAccessToken(bToken, true, ref _msg);

            if (!string.IsNullOrWhiteSpace(_param)) {
                var @params = HttpUtility.ParseQueryString(_param);
                var reportName = @params["pReport"] is string ? @params["pReport"].ToString() : null;
                _rtnArr = this.ExportToExcel(reportName, @params);

            }

            return _rtnArr;
        }

        private byte[] ExportToExcel(string pReportName, NameValueCollection @params) {
            byte[] _rtnArr = new byte[0];
            Report.IExcelReport report = null;
            switch (pReportName) {
                //生日名單
                case "rBirthdayReport":
                    report = new Report.BirthdayReport.BirthdayReport(@params);
                    break;
                //禮品卡名單（轉碼少於一億）
                case "rBirthdayReport002":
                    report = new Report.BirthdayReport.BirthdayReport002(@params);
                    break;
                // 退款表（澳門）
                case "rMFMBirthdayRefundReport":
                    report = new Report.BirthdayReport.MFMBirthdayRefundReport(@params);
                    break;
                //退款表（馬尼拉）
                case "rMNLBirthdayRefundReport":
                    report = new Report.BirthdayReport.MNLBirthdayRefundReport(@params);
                    break;
                //批核表（澳門VIP）
                case "rMFMBirthdayApprovalReport":
                    report = new Report.BirthdayReport.MFMBirthdayApprovalReport(@params);
                    break;
                //批核表（馬尼拉）
                case "rMNLBirthdayApprovalReport":
                    report = new Report.BirthdayReport.MNLBirthdayApprovalReport(@params);
                    break;
                //批核表（星級及玩家）
                case "rStarBirthdayApprovalReport":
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

    }
}
