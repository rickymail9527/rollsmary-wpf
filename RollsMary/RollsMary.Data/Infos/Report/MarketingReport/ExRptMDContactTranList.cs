using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    public class ExRptMDContactTranList : BaseExcelReport, IExcelReport {
        const int _startRowNum = 5;

        public ExRptMDContactTranList(NameValueCollection valCollect) {
            __valCollect = valCollect;
            InitParam();
        }

        public byte[] ExportExcelReport() {



            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            //if (__valCollect["pTeamRID"] is string) long.TryParse(__valCollect["pTeamRID"].ToString(), out pTeamRID);



            string _templatePath = __currDirectory + "ExcelTemplate\\ExRptMDContactTranList.xlsx"; // Server.MapPath("~/ExcelTemplate/RptIOUPenaltyPreview.xlsx");
            __excel = ExcelFile.Load(_templatePath);
            ReportInfo _info = new ReportInfo();

            try {
                List<GetRptMDContactTranListResult> _Data = new List<GetRptMDContactTranListResult>();
                _Data = _info.GetRptMDContactTranList(0, pYearMth, LoginInfo.wLineGrp, "", 0);


                int _excelSheet = 0;

                ExcelWorksheet _ws = __excel.Worksheets[_excelSheet];
                _excelSheet++;

                //set header
                _ws.Cells["B2"].Value = DateTime.Now.ToString();
                if (_Data.Count() > 0) {
                    int _rowNum = _startRowNum;
                    string _rowNumStr = _rowNum.ToString();
                    //fill content
                    foreach (GetRptMDContactTranListResult item in _Data) {

                        _ws.Cells["A" + _rowNumStr].Value = item.wRefNo;
                        _ws.Cells["B" + _rowNumStr].Value = item.wAgentCode_Display;
                        _ws.Cells["C" + _rowNumStr].Value = item.wAgentCName;
                        // _ws.Cells["D" + _rowNumStr].Value = item.wAgentType == "AGENT" ? Lang.wAgent : Lang.txtPlayer;
                        _ws.Cells["D" + _rowNumStr].Value = Share.Global.OptionLst.AgentIdentityDtlV2Lst.Options.Where(x => x.Key == item.wAgentType).Select(x => x.Title).FirstOrDefault() ?? "";
                        _ws.Cells["E" + _rowNumStr].Value = item.wIsStarlevel == 'Y' ? Lang.global_txtYes : Lang.txtFalse;
                        _ws.Cells["F" + _rowNumStr].Value = item.wContactTypeName;
                        _ws.Cells["G" + _rowNumStr].Value = item.wCategoryTypeName;
                        _ws.Cells["H" + _rowNumStr].Value = item.wDateFrom.Value.ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["I" + _rowNumStr].Value = item.wDateTo.Value.ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["J" + _rowNumStr].Value = item.wLocation;
                        _ws.Cells["K" + _rowNumStr].Value = Share.Global.OptionLst.CRMContactTranStatusOpt.Options.Where(x => x.Key == item.wContactStatus).Select(x => x.Title).FirstOrDefault();
                        _ws.Cells["L" + _rowNumStr].Value = item.wUpdDt.Value.ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["M" + _rowNumStr].Value = item.wUpdByCname;
                        //_ws.Cells["N" + _rowNumStr].Value = item.wSource;
                        _ws.Cells["N" + _rowNumStr].Value = item.wFollowTeamName;
                        _ws.Cells["O" + _rowNumStr].Value = item.wFollowUsrName;

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                } else {
                    _ws.Cells["A" + _startRowNum.ToString()].Value = Lang.txtMsgNoRecord;
                }
                return ExportExcelStream(__excel);

            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;

        }
    }
}
