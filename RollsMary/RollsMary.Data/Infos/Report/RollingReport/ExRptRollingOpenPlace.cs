using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;

namespace RollsMary.Data.Infos.Report.Rolling {
    /// <summary>
    /// 開戶地點轉碼報表
    /// </summary>
    public class ExRptRollingOpenPlace : BaseExcelReport, IExcelReport {

        public ExRptRollingOpenPlace(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pShareGrpStr = "";
            string pIncludeProgramRolling = "N";
            string pWithHiddenPlay = "N";//OP#44929,保密玩

            if (__valCollect["pShareGrpStr"] is string) pShareGrpStr = __valCollect["pShareGrpStr"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            if (__valCollect["pIncludeProgramRolling"] is string) pIncludeProgramRolling = __valCollect["pIncludeProgramRolling"].ToString();
            if (__valCollect["pWithHiddenPlay"] is string) pWithHiddenPlay = __valCollect["pWithHiddenPlay"].ToString();


            ReportInfo _info = new ReportInfo();
            try {

                List<GetRptRollingSummaryByShareGrpResult> allList = _info.GetRptRollingSummaryByShareGrp(pYearMth, pShareGrpStr, pIncludeInactiveAccount, pIncludeProgramRolling, pWithHiddenPlay);

                string _templatePath = __currDirectory + "ExcelTemplate\\AtRptRollingOpenPlace.xlsx";
                __excel.LoadXlsx(_templatePath, XlsxOptions.None);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                string _companiesStr = "";
                if (pShareGrpStr.Contains("XX")) {
                    _companiesStr += "XX" + " [" + _info.GetRptFnCompaniesStr(String.Empty, String.Empty, "21,25,26,80", StatusType.ALL) + "], ";
                }
                if (pShareGrpStr.Contains("ZZ")) {
                    _companiesStr += "ZZ" + " [" + _info.GetRptFnCompaniesStr(String.Empty, String.Empty, "80,85", StatusType.ALL) + "], ";
                }
                if (pShareGrpStr.Contains("JJ")) {
                    _companiesStr += "JJ" + " [" + _info.GetRptFnCompaniesStr(String.Empty, String.Empty, "36,43", StatusType.ALL) + "], ";
                }
                if (pShareGrpStr.Contains("EO")) {
                    _companiesStr += "EO" + " [" + _info.GetRptFnCompaniesStr(String.Empty, String.Empty, "54", StatusType.ALL) + "], ";
                }
                if (_companiesStr != "") {
                    pCompaniesStr = _companiesStr.Substring(0, _companiesStr.Length - 2);
                }


                _tempWS.Cells["B2"].Value = pCompaniesStr;
                _tempWS.Cells["H2"].Value = __compMainName;
                _tempWS.Cells["H3"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATETIME);

                int _rowId = 4;
                foreach (var item in allList) {
                    _tempWS.Cells[_rowId, 0].Value = item.wCompName;
                    _tempWS.Cells[_rowId, 1].Value = item.wAgentCode_Display;
                    _tempWS.Cells[_rowId, 2].Value = item.wCName;
                    _tempWS.Cells[_rowId, 3].Value = item.wCurrCode;
                    _tempWS.Cells[_rowId, 4].Value = item.wShowType;
                    _tempWS.Cells[_rowId, 5].Value = item.wTotRoll / 10000;
                    _tempWS.Cells[_rowId, 6].Value = item.wTotRoll_Instant / 10000;
                    _tempWS.Cells[_rowId, 7].Value = item.wTotRoll_AfterInstant / 10000;
                    _rowId++;
                }
                return ExportExcelStream(__excel);

            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }
    }
}
