using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    ///  查詢-->大額名單報表 ->列印
    ///  Export55RptAccTypeUpDn
    /// </summary>
    public class ExRptHighDepositAgent : BaseExcelReport, IExcelReport {

        public ExRptHighDepositAgent(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            string pAgentCode = String.Empty;
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            ReportInfo _info = new ReportInfo();
            try {
                List<GetRptHighDepositAgentLstResult> _HighDepositAgentLst = _info.GetRptHighDepositAgentLst(pAgentCodeIn).ToList();

                string _templatePath = __currDirectory + "ExcelTemplate\\RptHighDepositAgentLst.xlsx"; //Server.MapPath("~/ExcelTemplate/RptHighDepositAgentLst.xlsx");
                __excel = ExcelFile.Load(_templatePath);

                ExcelWorksheet _ws = __excel.Worksheets[0];

                //大額名單報表
                _ws.Cells["B2"].Value = (pAgentCName != "") ? pAgentCName : Lang.global_txtAll;
                _ws.Cells["E2"].Value = __compMainName;
                _ws.Cells["G2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                int _startRow = 4;

                if (_HighDepositAgentLst.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    foreach (var item in _HighDepositAgentLst) {
                        _ws.Cells["A" + _rowNumStr].Value = item.wAgentCode_Display;//戶口
                        _ws.Cells["B" + _rowNumStr].Value = item.wAgentCName;//姓名
                        _ws.Cells["C" + _rowNumStr].Value = string.IsNullOrWhiteSpace(item.wHighLevel) ? "" : HighLevelOptLst.Options.Where(w => w.Key == item.wHighLevel).FirstOrDefault()?.Title;//大額層級
                        _ws.Cells["D" + _rowNumStr].Value = item.wStoreCashChipHKD == null ? 0.ToString(ConstantString.STR_AMT_FORMAT) : ((decimal)item.wStoreCashChipHKD / 10000).ToString(ConstantString.STR_AMT_FORMAT); // 存卡(折算港幣)(萬)
                        _ws.Cells["E" + _rowNumStr].Value = item.wMthInterestAmtHKD == null ? 0.ToString(ConstantString.STR_AMT_FORMAT) : ((decimal)item.wMthInterestAmtHKD / 10000).ToString(ConstantString.STR_AMT_FORMAT);//月息(折算港幣)(萬) 
                        _ws.Cells["F" + _rowNumStr].Value = item.wHoldChipAmtHKD == null ? 0.ToString(ConstantString.STR_AMT_FORMAT) : ((decimal)item.wHoldChipAmtHKD / 10000).ToString(ConstantString.STR_AMT_FORMAT);//凍結存款(折算港幣)(萬)
                        _ws.Cells["G" + _rowNumStr].Value = item.wHighDepositAmtHKD == null ? 0.ToString(ConstantString.STR_AMT_FORMAT) : ((decimal)item.wHighDepositAmtHKD / 10000).ToString(ConstantString.STR_AMT_FORMAT);//存卡加月息減凍結存款總額(折算港幣)(萬)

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
