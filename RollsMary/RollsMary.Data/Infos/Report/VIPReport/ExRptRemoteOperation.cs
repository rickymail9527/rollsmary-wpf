using GemBox.Spreadsheet;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 53. 遙距指令報表
    /// Export53RptRemoteOperation
    /// </summary>
    public class ExRptRemoteOperation : BaseExcelReport, IExcelReport {

        public ExRptRemoteOperation(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            bool pShowUsrId = true;

            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);

            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pShowUsrId"] is string) pShowUsrId = __valCollect["pShowUsrId"].ToString() == "Y" ? true : false;

            string _pTypeName = String.Empty;
            if (!string.IsNullOrWhiteSpace(pType))
                switch (Utils.ParseEnum<RemoteOpType>(pType)) {
                    case RemoteOpType.ROLL:
                        _pTypeName = Lang.txtRoll;
                        break;
                    case RemoteOpType.ROLL_C:
                        _pTypeName = Lang.txtAddCapital;
                        break;
                    case RemoteOpType.STORE_M:
                        _pTypeName = Lang.txtStore_Marker;
                        break;
                    case RemoteOpType.CHIP_B:
                        _pTypeName = Lang.txtChipTranTypeB;
                        break;
                    default:
                        break;
                }


            string _templatePath = __currDirectory + "ExcelTemplate\\RptRemoteOperation.xlsx"; //Server.MapPath("~/ExcelTemplate/RptRemoteOperation.xlsx");
            ReportInfo _info = new ReportInfo();
            try {
                //*wcf start
                var _lst = _info.GetRemoteOperationList(pCompNo, pFDate, pTDate, pType, pLineGrp).ToList();

                if (pCompNo == 0)
                    pCompaniesStr = Lang.typeCompAll;
                else {
                    string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    if (_companiesStr != null) {
                        pCompaniesStr = _companiesStr;
                    }
                }
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                _ws.Cells["A1"].Value = __compGroupName + Lang.typeRREMOTEOPERATIONRPT_Report;
                _ws.Cells["B2"].Value = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATE));
                _ws.Cells["B3"].Value = (string.IsNullOrWhiteSpace(_pTypeName) && string.IsNullOrWhiteSpace(pType)) ? Lang.global_txtAll : _pTypeName;
                _ws.Cells["B4"].Value = pCompaniesStr;
                _ws.Cells["N4"].Value = Lang.txtPrintDate + ": " + __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["N3"].Value = Lang.txtPrintLocation + ": " + __compMainName;
                int _startRow = 6;

                if (_lst.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();

                    foreach (var _item in _lst) {
                        _ws.Cells["A" + _rowNumStr].Value = _item.wTypeName;
                        _ws.Cells["B" + _rowNumStr].Value = _item.wAgentCodeWithCardCode;
                        _ws.Cells["C" + _rowNumStr].Value = pShowUsrId ? _item.wAuthPerson : _item.wAuthPersonName;
                        _ws.Cells["D" + _rowNumStr].Value = pShowUsrId ? _item.wRequestUsrId : _item.wRequestUpdByName;
                        _ws.Cells["E" + _rowNumStr].Value = _item.wRequestDtStr;
                        _ws.Cells["F" + _rowNumStr].Value = _item.wCompName;
                        _ws.Cells["G" + _rowNumStr].Value = _item.wTableName;
                        _ws.Cells["H" + _rowNumStr].Value = _item.wCashAmtStr;
                        _ws.Cells["I" + _rowNumStr].Value = _item.wMarkerAmtStr;
                        _ws.Cells["J" + _rowNumStr].Value = _item.wStoreMarkerAmt;
                        _ws.Cells["K" + _rowNumStr].Value = _item.wChipAmtStr;
                        _ws.Cells["L" + _rowNumStr].Value = _item.wChipAgentCode;
                        _ws.Cells["M" + _rowNumStr].Value = _item.wRollAmtStr;
                        _ws.Cells["N" + _rowNumStr].Value = _item.wStatusStr;
                        _ws.Cells["O" + _rowNumStr].Value = _item.wCommAmtStr;
                        _ws.Cells["P" + _rowNumStr].Value = _item.wStatusStr;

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