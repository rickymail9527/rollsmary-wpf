using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Data.Infos.Report {
    public class KPIMDMARKERDTLRPT : BaseExcelReport, IExcelReport {
        const int _startRowNum = 2;
        public string __pType = "";

        public KPIMDMARKERDTLRPT(NameValueCollection valCollect, string pType = "") {
            __valCollect = valCollect;
            __pType = pType;
            InitParam();
        }

        public byte[] ExportExcelReport() {
            //string pAgentCodeIn = "";
            string pYearMth = "";

            //if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\KPIRptMarkerDtl.xlsx";
            if (__pType == "Y")
                _templatePath = __currDirectory + "ExcelTemplate\\KPIRptMarkerOpDtl.xlsx";

            __excel = ExcelFile.Load(_templatePath);
            ReportInfo _info = new ReportInfo();
            string isMask = _info.GetSysTable_ByItemCode("MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();
            // string isMask = StaticSysInfo.mSysTable.Where(a => a.wItemCode == "MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();

            try {
                List<SetProcessMDKPICommResult> _Data = new List<SetProcessMDKPICommResult>();
                if (__pType == "Y")
                    _Data = _info.SetProcessMDKPIComm(pYearMth, "KPIMDMARKERDTLRPT_OP", "N");
                else
                    _Data = _info.SetProcessMDKPIComm(pYearMth, "KPIMDMARKERDTLRPT", "N");

                int _excelSheet = 0;

                ExcelWorksheet _ws = __excel.Worksheets[_excelSheet];
                _excelSheet++;

                ////set header
                //string _mainCompanyStr = _info.GetRptFnCompaniesStrByCompNoByLang(String.Empty, String.Empty, __compMainNo, pLangCode);
                //// _ws.Cells["B2"].Value = pTeamRID; //小組
                //_ws.Cells["B2"].Value = pYearMth; //週期
                ////_ws.Cells["H2"].Value = RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsAll.Where(a => a.KeyID == pDeptRID).Select(a => a.Title).FirstOrDefault(); //部門
                //_ws.Cells["E2"].Value = _mainCompanyStr;
                //_ws.Cells["H2"].Value = DateTime.Now.ToString();

                int _rowNum = _startRowNum;
                string _rowNumStr = _rowNum.ToString();
                //fill content
                if (__pType == "Y") {
                    foreach (SetProcessMDKPICommResult item in _Data) {
                        _ws.Cells["A" + _rowNumStr].Value = item.wCurDateTime.Value.ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["B" + _rowNumStr].Value = item.wYearMth;
                        _ws.Cells["C" + _rowNumStr].Value = item.wAgentCode_Display;
                        _ws.Cells["D" + _rowNumStr].Value = isMask == "Y" ? "***" : item.wAgentCName;
                        _ws.Cells["E" + _rowNumStr].Value = item.wRefNo;
                        _ws.Cells["F" + _rowNumStr].Value = FormatAmount(item.wMarkerAmtHKD);
                        _ws.Cells["G" + _rowNumStr].Value = FormatAmount(item.wOutStandingAmtHKD);
                        _ws.Cells["H" + _rowNumStr].Value = FormatAmount(item.wRollIOUComm);
                        _ws.Cells["I" + _rowNumStr].Value = item.wCommM_Amt;
                        _ws.Cells["J" + _rowNumStr].Value = FormatAmount(item.wSettleMarkerAmt);
                        //_ws.Cells["L" + _rowNumStr].Value = item.wReturnMCommRate;
                        _ws.Cells["K" + _rowNumStr].Value = item.wReturnIOUCommAmt;
                        _ws.Cells["L" + _rowNumStr].Value = item.wDetailRemark;
                        _ws.Cells["M" + _rowNumStr].Value = item.wFinalRoleCommAmt;
                        _ws.Cells["N" + _rowNumStr].Value = item.wAgentLevelIsStopM == "Y" ? Lang.txtAgentLevelIsStopM : "";
                        _ws.Cells["O" + _rowNumStr].Value = item.wOperateRefNo;
                        _ws.Cells["P" + _rowNumStr].Value = Share.Global.OptionLst.RollSource.Options_RollSource_Operate_All.Where(x => x.Key == item.wRollSource).Select(x => x.Title).FirstOrDefault() ?? "";
                        _ws.Cells["Q" + _rowNumStr].Value = FormatAmount(item.wCapitalAmtHKD);


                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                } else {
                    foreach (SetProcessMDKPICommResult item in _Data) {

                        _ws.Cells["A" + _rowNumStr].Value = item.wTeamName;
                        _ws.Cells["B" + _rowNumStr].Value = item.wUsrCName;
                        _ws.Cells["C" + _rowNumStr].Value = item.wCurDateTime.Value.ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["D" + _rowNumStr].Value = item.wYearMth;
                        _ws.Cells["E" + _rowNumStr].Value = item.wAgentCode_Display;
                        _ws.Cells["F" + _rowNumStr].Value = isMask == "Y" ? "***" : item.wAgentCName;
                        _ws.Cells["G" + _rowNumStr].Value = item.wRefNo;
                        _ws.Cells["H" + _rowNumStr].Value = FormatAmount(item.wMarkerAmtHKD);
                        _ws.Cells["I" + _rowNumStr].Value = FormatAmount(item.wOutStandingAmtHKD);
                        _ws.Cells["J" + _rowNumStr].Value = item.wCommM_Amt;
                        _ws.Cells["K" + _rowNumStr].Value = FormatAmount(item.wSettleMarkerAmt);
                        //_ws.Cells["L" + _rowNumStr].Value = item.wReturnMCommRate;
                        _ws.Cells["L" + _rowNumStr].Value = item.wReturnIOUCommAmt;
                        _ws.Cells["M" + _rowNumStr].Value = item.wDetailRemark;
                        _ws.Cells["N" + _rowNumStr].Value = item.wAgentLevelIsStopM == "Y" ? Lang.txtAgentLevelIsStopM : "";
                        _ws.Cells["O" + _rowNumStr].Value = item.wOperateRefNo;
                        _ws.Cells["P" + _rowNumStr].Value = Share.Global.OptionLst.RollSource.Options_RollSource_Operate_All.Where(x => x.Key == item.wRollSource).Select(x => x.Title).FirstOrDefault() ?? "";
                        _ws.Cells["Q" + _rowNumStr].Value = FormatAmount(item.wCapitalAmtHKD);


                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                }

                return ExportExcelStream(__excel);

            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;

        }

        private string FormatAmount(decimal? pValue) {
            if (pValue != null && pValue != 0) {
                return (pValue.Value / 10000).ToString(ConstantString.STR_AMT_FORMAT_SHORT);
            }
            return "0";
        }
    }
}
