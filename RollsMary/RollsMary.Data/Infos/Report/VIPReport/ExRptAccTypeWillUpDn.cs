using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report.VIPReport {
    /// <summary>
    /// 尊華會將升級&維持身份報表
    /// </summary>
    public class ExRptAccTypeWillUpDn : BaseExcelReport, IExcelReport {
        public ExRptAccTypeWillUpDn(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pIncludeInactiveAgent = "";
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentID"] is string) pAgentCode = __valCollect["pAgentID"].ToString();
            if (__valCollect["pDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pDate"].ToString());
            if (__valCollect["pSearchType"] is string) pSearchType = __valCollect["pSearchType"].ToString();
            if (__valCollect["pIncludeInactiveAgent"] is string) pIncludeInactiveAgent = __valCollect["pIncludeInactiveAgent"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptAccTypeWillUpDn.xlsx";
            ReportInfo _info = new ReportInfo();
            try {

                List<GetRptAccTypeWillUpDnResult> _lst = new List<GetRptAccTypeWillUpDnResult>();

                _lst = _info.GetRptAccTypeWillUpDn(pAgentCodeIn, pFDate, pSearchType, pIncludeInactiveAgent);

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                _ws.Cells["B2"].Value = (pAgentCode != "") ? pAgentCode : Lang.global_txtAll;
                _ws.Cells["B3"].Value = ((pFDate == null) ? "" : pFDate.Value.ToString(ConstantString.STR_DATE));
                _ws.Cells["E2"].Value = AccTypeWillUpDnOptLst.OptionsAll.Where(w => w.Key == pSearchType).FirstOrDefault()?.Title;
                _ws.Cells["E3"].Value = pIncludeInactiveAgent == "Y" ? Lang.global_txtYes : Lang.global_txtNo;
                _ws.Cells["K2"].Value = __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");
                _ws.Cells["K3"].Value = __compMainName;
                int _startRow = 5;

                if (_lst.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();

                    foreach (var item in _lst) {
                        _ws.Cells["A" + _rowNumStr].Value = item.wAgentCodeIn;
                        _ws.Cells["B" + _rowNumStr].Value = item.wAgentCode_Old;
                        _ws.Cells["C" + _rowNumStr].Value = item.wAgentCName;
                        _ws.Cells["D" + _rowNumStr].Value = AgentTypeAccOptLst.Options.Where(w => w.Key == item.wAgentType).FirstOrDefault()?.Title;
                        _ws.Cells["E" + _rowNumStr].Value = AgentAccountTypeLst.Options_All.Where(w => w.Key == item.wAccountType).FirstOrDefault()?.Title;
                        _ws.Cells["F" + _rowNumStr].Value = item.wWillUp == "Y" ? Lang.global_txtYes : Lang.global_txtNo;
                        _ws.Cells["G" + _rowNumStr].Value = item.wWillUp == "Y" ? AgentAccountTypeLst.Options_All.Where(w => w.Key == item.wWillUpAccountType).FirstOrDefault()?.Title : "--";
                        _ws.Cells["H" + _rowNumStr].Value = item.wWillUp == "Y" ? (item.wWillUpRollingAmtHKD.Value / 10000).ToString(ConstantString.STR_AMT_FORMAT) : "--";
                        _ws.Cells["I" + _rowNumStr].Value = item.wWillUp == "Y" ? (item.wWillUpMoreRollingAmtHKD.Value / 10000).ToString(ConstantString.STR_AMT_FORMAT) : "--";
                        _ws.Cells["J" + _rowNumStr].Value = item.wWillUp == "Y" ? (item.wToNextGadePercent.Value * 100).ToString(ConstantString.STR_PERCENT_FORMAT) : "--";
                        _ws.Cells["K" + _rowNumStr].Value = item.wWillDown == "Y" ? Lang.global_txtYes : Lang.global_txtNo;
                        _ws.Cells["L" + _rowNumStr].Value = item.wWillDown == "Y" ? AgentAccountTypeLst.Options_All.Where(w => w.Key == item.wWillDownAccountType).FirstOrDefault()?.Title : "--";
                        _ws.Cells["M" + _rowNumStr].Value = item.wWillDown == "Y" ? (item.wWillDownRollingAmtHKD.Value / 10000).ToString(ConstantString.STR_AMT_FORMAT) : "--";
                        _ws.Cells["N" + _rowNumStr].Value = item.wWillDown == "Y" ? (item.wWillDownMoreRollingAmtHKD.Value / 10000).ToString(ConstantString.STR_AMT_FORMAT) : "--";
                        _ws.Cells["O" + _rowNumStr].Value = item.wWillDown == "Y" ? (item.wToKeepGadePercent.Value * 100).ToString(ConstantString.STR_PERCENT_FORMAT) : "--";
                        _ws.Cells["P" + _rowNumStr].Value = item.wMDFollowTeamName;
                        _ws.Cells["Q" + _rowNumStr].Value = item.wMDFollowUserName;
                        _ws.Cells["R" + _rowNumStr].Value = item.wVIPFollowTeamName;
                        _ws.Cells["S" + _rowNumStr].Value = item.wVIPFollowUserName;

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }
    }
}
