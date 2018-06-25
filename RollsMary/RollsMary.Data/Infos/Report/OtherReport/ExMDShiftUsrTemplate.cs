using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;

namespace RollsMary.Data.Infos.Report.OtherReport {
    public class ExMDShiftUsrTemplate : BaseExcelReport, IExcelReport {
        public ExMDShiftUsrTemplate(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }
        public byte[] ExportExcelReport() {
            string pDept = "";
            int pPageSize = 10;
            long pOperateLocationGrp = 0;
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pDept"] is string) pDept = __valCollect["pDept"].ToString();
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pOperateLocationGrp"] is string) long.TryParse(__valCollect["pOperateLocationGrp"].ToString(), out pOperateLocationGrp);
            if (__valCollect["pPageSize"] is string) int.TryParse(__valCollect["pPageSize"].ToString(), out pPageSize);

            string _templatePath = __currDirectory + "ExcelTemplate\\RptMDShiftUserTemplate.xlsx";
            ReportInfo _info = new ReportInfo();
            try {
                List<GetShiftUserLstResult> _lst = _info.GetShiftUserLst(pCompNo, pCageCodeIn, pFDate, pTDate, pLineGrp, null, null, pPageSize, pDept, pType, pOperateLocationGrp);
                int _startRow = 2;
                int _rowNum = _startRow;
                string _rowNumStr = _rowNum.ToString();

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                foreach (var item in _lst) {
                    _ws.Cells["A" + _rowNumStr].Value = item.wDutyCageCodeIn.ToString();
                    _ws.Cells["B" + _rowNumStr].Value = item.wShift.ToString();
                    _ws.Cells["C" + _rowNumStr].Value = item.wStartDt.Value.ToString(ConstantString.STR_DATE);
                    _ws.Cells["D" + _rowNumStr].Value = item.wEndDt.Value.ToString(ConstantString.STR_DATE);
                    _ws.Cells["E" + _rowNumStr].Value = item.wStartDt.Value.ToString(ConstantString.STR_DATE_HOURMIN);
                    _ws.Cells["F" + _rowNumStr].Value = item.wEndDt.Value.ToString(ConstantString.STR_DATE_HOURMIN);
                    _ws.Cells["G" + _rowNumStr].Value = item.wShiftUsrId.ToString();
                    _ws.Cells["H" + _rowNumStr].Value = item.wUserCName.ToString();
                    _ws.Cells["I" + _rowNumStr].Value = item.wDeptCode.ToString();


                    _rowNum++;
                    _rowNumStr = _rowNum.ToString();
                }
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);// SysUtil.WriteEvtLog("error", "ExcelExport-ExportAtRptChipTran excel", ex);
            }
            return __streamArr;

        }
    }
}
