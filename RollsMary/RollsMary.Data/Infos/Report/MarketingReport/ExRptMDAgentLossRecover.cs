using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Data.Infos.Report.MarketingReport {
    public class ExRptMDAgentLossRecover : BaseExcelReport, IExcelReport {
        public ExRptMDAgentLossRecover(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            try {
                if (__valCollect["pStatus"] is string) pStatus = __valCollect["pStatus"].ToString();
                if (__valCollect["pAccType"] is string) pAccType = __valCollect["pAccType"].ToString();
                if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
                if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());

                var _info = new ReportInfo();
                List<GetRptMDAgentLossRecoverResult> _mdAgentLossRecoverLst = _info.GetRptMDAgentLossRecover(pStatus, pAccType, pFDate, pTDate);
                string isMask = _info.GetSysTable_ByItemCode("MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();
                //string isMask = StaticSysInfo.mSysTable.Where(a => a.wItemCode == "MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();

                string _templatePath = __currDirectory + "ExcelTemplate\\RptMDAgentLossRecover.xlsx";
                __excel = ExcelFile.Load(_templatePath);



                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                // MD戶口
                //_tempWS.Cells["A1"].Value = Lang.txtMDAgentLossRecover;
                _tempWS.Cells["G2"].Value = Lang.txtPrintDate;
                _tempWS.Cells["H2"].Value = __localDateTimeNow.ToString("yyyy/MM/dd HH:mm");

                int _tempStartRow = 5;

                if (_mdAgentLossRecoverLst.Count > 0) {
                    int _rowNum = _tempStartRow;
                    string _rowNumStr = _rowNum.ToString();
                    foreach (var item in _mdAgentLossRecoverLst) {
                        _tempWS.Cells["A" + _rowNumStr].Value = item.wAgentCodeIn;
                        _tempWS.Cells["B" + _rowNumStr].Value = item.wAgentCode_Old;
                        _tempWS.Cells["C" + _rowNumStr].Value = isMask == "Y" ? "***" : item.wAgentCName;
                        _tempWS.Cells["D" + _rowNumStr].Value = item.wAgentType == null ? null : Share.Global.OptionLst.AgentGamblersOptLst.Options.Where(x => x.Key.Equals(item.wAgentType)).Select(x => x.Title).FirstOrDefault();
                        _tempWS.Cells["E" + _rowNumStr].Value = item.wAccountType == null ? "-" : Share.Global.OptionLst.AgentAccountTypeLst.Options_All.Where(x => x.Key.Equals(item.wAccountType)).Select(x => x.Title).FirstOrDefault(); ;
                        _tempWS.Cells["F" + _rowNumStr].Value = item.wCreateDate == null ? "-" : item.wCreateDate.ToString(ConstantString.STR_DATE);
                        _tempWS.Cells["G" + _rowNumStr].Value = item.wTeamName;
                        _tempWS.Cells["H" + _rowNumStr].Value = item.wMemberName;
                        _tempWS.Cells["I" + _rowNumStr].Value = item.wRecovery;
                        _tempWS.Cells["J" + _rowNumStr].Value = item.wFirstDate == null ? "-" : ((DateTime)item.wFirstDate).ToString(ConstantString.STR_DATE);
                        _tempWS.Cells["K" + _rowNumStr].Value = item.wSecondDate == null ? "-" : ((DateTime)item.wSecondDate).ToString(ConstantString.STR_DATE);
                        _tempWS.Cells["L" + _rowNumStr].Value = item.wThirdDate == null ? "-" : ((DateTime)item.wThirdDate).ToString(ConstantString.STR_DATE);

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }

                } else {
                    _tempWS.Cells["A" + _tempStartRow.ToString()].Value = Lang.global_msgNoRecord;
                }
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
