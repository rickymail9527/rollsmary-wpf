using GemBox.Spreadsheet;
using RollsMary.Data.DataContext;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using System.Text.RegularExpressions;

namespace RollsMary.Data.Infos.Report.BirthdayReport {
    public class MNLBirthdayApprovalReport : BaseExcelReport, IExcelReport {
        public MNLBirthdayApprovalReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        private string __birthday;
        private string __month;
        private string __day;
        public byte[] ExportExcelReport() {
            var _info = new VIP.VIPInfo();
            string _templatePath = __currDirectory + "ExcelTemplate\\MNLBirthdayApprovalRpt.xlsx";

            try {
                var _msg = string.Empty;

                var _filterLst = new Dictionary<string, string> {
                 { "pYear", __valCollect["pYear"].ToString() },
                 { "pMonth", __valCollect["pMonth"].ToString() },
                 { "pRegion", __valCollect["pRegion"].ToString() }
                };
                var _rt = new RequestModels.VIP.GetRptBirthdayApprovalRt {
                    pXMLFilter = $"<Filter {string.Join(" ", _filterLst.Select(item => $"{item.Key}=\"{item.Value}\""))}/>",
                    bIp = Share.Global.LoginInfo.wCurrentIp
                };

                List<GetRptBirthdayApprovalResult> _lst = new List<GetRptBirthdayApprovalResult>();
                _lst = _info.GetRptBirthdayApproval(_rt, ref _msg);

                if (_lst.Count == 0) {
                    return new byte[0];
                }
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                _tempWS.Cells["I5"].Value = String.Format("欠過期M 數\r\n(至{0})", DateTime.Now.ToShortDateString());
                ExcelWorksheet _ws = __excel.Worksheets.AddCopy("批核表(馬尼拉)", _tempWS);

                //股東lst
                List<GetRptBirthdayApprovalResult> _shareLst = _lst.Where(obj => obj.wAgentIdentity == "SHARE" || obj.wAgentIdentity == "SEC_SHARE").ToList();
                //代理/玩家 lst
                List<GetRptBirthdayApprovalResult> _otherLst = _lst.Where(obj => obj.wAgentIdentity.Contains("AGENT") || obj.wAgentIdentity.Contains("GAMBLERS")).ToList();

                int _shareTotal = _shareLst.Count();
                int _shareRow = 7;
                for (int i = 0; i < _shareTotal - 1; i++) {
                    _ws.Rows[_shareRow].InsertCopy(1, _ws.Rows[5]);
                    _ws.Rows[_shareRow + 1].InsertCopy(1, _ws.Rows[6]);

                    _shareRow += 2;
                }

                int _otherTotal = _otherLst.Count();
                int _otherRow = _shareTotal > 1 ? _shareTotal * 2 + 10 : 12; //0/1:--12 2:14  3:16
                for (int i = 0; i < _otherTotal - 1; i++) {
                    _ws.Rows[_otherRow].InsertCopy(1, _tempWS.Rows[10]);
                    _ws.Rows[_otherRow + 1].InsertCopy(1, _tempWS.Rows[11]);

                    _otherRow += 2;
                }

                int _beginNo = 6;
                string _beginRow = _beginNo.ToString();
                string _remark = string.Empty;

                if (_shareTotal > 0) {

                    CellRange crSum = _ws.Rows[5 + _shareTotal * 2].Cells;
                    crSum["J"].Formula = string.Format("=SUM(J{0}:J{1})", _beginNo, _beginNo - 1 + _shareTotal * 2);
                    crSum["L"].Formula = string.Format("=SUM(L{0}:L{1})", _beginNo, _beginNo - 1 + _shareTotal * 2);

                    foreach (var item in _shareLst) {

                        SetExcelData(item);

                        //戶口號碼
                        _ws.Cells["A" + _beginRow].Value = item.wAgentCode_Display;
                        //姓名
                        _ws.Cells["B" + _beginRow].Value = item.wPersonName;
                        //身份類別
                        _ws.Cells["C" + _beginRow].Value = item.wAgentIdentityName;
                        //生日日期
                        _ws.Cells["D" + _beginRow].Value = __day;
                        //年齡
                        _ws.Cells["E" + _beginRow].Value = DateTime.Now.Year - (item.wYear) + 1;
                        //性別
                        _ws.Cells["F" + _beginRow].Value = item.wGender;
                        //生日日期資訊來源
                        _ws.Cells["G" + _beginRow].Value = item.wSource;
                        //平均轉碼
                        _ws.Cells["H" + _beginRow].Value = MoneyConvertChinese(item.wRollingAvgAmt.ToString(), false);//item.wRollingAvgAmt;
                                                                                                                      //欠M
                        _ws.Cells["I" + _beginRow].Value = item.wCreditAmt;
                        //生日預算
                        _ws.Cells["J" + _beginRow].Value = item.wBudgetAmt;
                        //計劃選購之禮物
                        _ws.Cells["K" + _beginRow].Value = item.wGiftDescription;
                        //禮物價值
                        _ws.Cells["L" + _beginRow].Value = item.wCostAmt;

                        if (item.wRate < 1) {
                            _remark = String.Format("{0}以當月送禮消費之{1}(即${2})作為生日消費，剩餘的消費比率由戶口其他身份再作分配。", item.wPersonIdentityName, item.wRate.ToString("P"), item.wBudgetAmt);
                        } else {
                            _remark = String.Format("{0}以當月送禮消費之100% (即${1}) 作為生日消費。", item.wPersonIdentityName, item.wBudgetAmt);
                        }

                        _beginNo++;
                        _beginRow = _beginNo.ToString();

                        _ws.Cells["B" + _beginRow].Value = _remark;

                        _beginNo++;
                        _beginRow = _beginNo.ToString();

                        __birthday = string.Empty;
                        __month = string.Empty;
                        __day = string.Empty;
                        _remark = string.Empty;
                    }
                }

                _beginNo = _shareTotal > 1 ? _shareTotal * 2 + 9 : 11;
                _beginRow = _beginNo.ToString();

                CellRange crSum_other = _ws.Rows[_beginNo + _otherTotal * 2 - 1].Cells;
                crSum_other["J"].Formula = string.Format("=SUM(J{0}:J{1})", _beginNo, _beginNo - 1 + _otherTotal * 2);
                crSum_other["L"].Formula = string.Format("=SUM(L{0}:L{1})", _beginNo, _beginNo - 1 + _otherTotal * 2);

                CellRange crSum_total = _ws.Rows[_beginNo + _otherTotal * 2].Cells;
                crSum_total["J"].Formula = string.Format("=SUM(J{0},J{1})", _beginNo - 3, _beginNo + _otherTotal * 2);
                crSum_total["L"].Formula = string.Format("=SUM(L{0},L{1})", _beginNo - 3, _beginNo + _otherTotal * 2);

                if (_otherTotal > 0) {
                    foreach (var item in _otherLst) {

                        SetExcelData(item);

                        //戶口號碼
                        _ws.Cells["A" + _beginRow].Value = item.wAgentCode_Display;
                        //姓名
                        _ws.Cells["B" + _beginRow].Value = item.wPersonName;
                        //身份類別
                        _ws.Cells["C" + _beginRow].Value = item.wAgentIdentityName;
                        //生日日期
                        _ws.Cells["D" + _beginRow].Value = __day;
                        //年齡
                        _ws.Cells["E" + _beginRow].Value = DateTime.Now.Year - (item.wYear) + 1;
                        //性別
                        _ws.Cells["F" + _beginRow].Value = item.wGender;
                        //生日日期資訊來源
                        _ws.Cells["G" + _beginRow].Value = item.wSource;
                        //平均轉碼
                        _ws.Cells["H" + _beginRow].Value = MoneyConvertChinese(item.wRollingAvgAmt.ToString(), false);//item.wRollingAvgAmt;
                                                                                                                      //欠M
                        _ws.Cells["I" + _beginRow].Value = item.wCreditAmt;
                        //生日預算
                        _ws.Cells["J" + _beginRow].Value = item.wBudgetAmt;
                        //計劃選購之禮物
                        _ws.Cells["K" + _beginRow].Value = item.wGiftDescription;
                        //禮物價值
                        _ws.Cells["L" + _beginRow].Value = item.wCostAmt;

                        if (item.wRate < 1) {
                            _remark = String.Format("{0}以當月送禮消費之{1}(即${2})作為生日消費，剩餘的消費比率由戶口其他身份再作分配。", item.wPersonIdentityName, item.wRate.ToString("P"), item.wBudgetAmt);
                        } else {
                            _remark = String.Format("{0}以當月送禮消費之100% (即${1}) 作為生日消費。", item.wPersonIdentityName, item.wBudgetAmt);
                        }

                        _beginNo++;
                        _beginRow = _beginNo.ToString();

                        _ws.Cells["B" + _beginRow].Value = _remark;

                        _beginNo++;
                        _beginRow = _beginNo.ToString();

                        __birthday = string.Empty;
                        __month = string.Empty;
                        __day = string.Empty;
                        _remark = string.Empty;
                    }
                }

                string _totalMoney = (_shareLst?.Sum(obj => obj.wCostAmt) + _otherLst?.Sum(obj => obj.wCostAmt)).ToString();

                _ws.Cells["A3"].Value = String.Format("貴賓服務及客戶關係發展部於{0}，因準備馬尼拉{1}年{2}月份生日禮物送給過億轉碼客戶，現購買以下產品，\r\n總值約澳門幣{3}(PHP {4})。現提取現金 PHP {5}購買禮物。", DateTime.Now.ToLongDateString().ToString(), __valCollect["pYear"].ToString(), __valCollect["pMonth"].ToString(), _totalMoney, MoneyConvertChinese(_totalMoney, true), "         ");

                __excel.Worksheets[0].Delete();


                return ExportExcelStream(__excel);

            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }
        private void SetExcelData(GetRptBirthdayApprovalResult item) {

            if (item.wCalendarType == "Solar") {
                __birthday = new DateTime(item.wYear, item.wMonth, item.wDay).ToString(ConstantString.STR_DATE);
                __month = item.wMonth.ToString();
                __day = item.wDay.ToString();
            } else if (item.wCalendarType == "Lunar") {
                var _solarDt = Share.CRM.Utils.ChineseCalendar.GetSolarDate(item.wYear, item.wMonth, item.wDay, item.wIsLeapMonth == 'Y');
                if (_solarDt != null)
                    __birthday = Share.CRM.Utils.ChineseCalendar.GetLunarYearMonthDay(_solarDt.Value);
                __month = (__birthday.Substring(__birthday.IndexOf("年") + 1, (__birthday.IndexOf("月") - __birthday.IndexOf("年") - 1)));
                __day = (__birthday.Substring(__birthday.IndexOf("月") + 1));
            }

        }


        private string MoneyConvertChinese(string money, bool isToMoney) {
            string s = double.Parse(money).ToString("#L#E#D#C#K#E#D#C#J#E#D#C#I#E#D#C#H#E#D#C#G#E#D#C#F#E#D#C#.0B0A");
            string d = Regex.Replace(s, @"((?<=-|^)[^1-9]*)|((?'z'0)[0A-E]*((?=[1-9])|(?'-z'(?=[F-L\.]|$))))|((?'b'[F-L])(?'z'0)[0A-L]*((?=[1-9])|(?'-z'(?=[\.]|$))))", "${b}${z}");
            d = double.Parse(money) < 0 ? "-" + d : d;
            if (isToMoney) {
                return Regex.Replace(d, ".", delegate (Match m) { return "负圆空零壹贰叁肆伍陆柒捌玖空空空空空空空分角拾佰仟万億兆京垓秭穰"[m.Value[0] - '-'].ToString(); });
            } else {
                return Regex.Replace(d, ".", delegate (Match m) { return "负圆空零一二三四五六七八九空空空空空空空分角十百千萬億兆京垓秭穰"[m.Value[0] - '-'].ToString(); });
            }
        }
    }
}
