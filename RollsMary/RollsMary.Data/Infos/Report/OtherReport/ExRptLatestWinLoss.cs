using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.SUNERP.ReportContext;
using RollsMary.Data.Infos.Core;
using RollsMary.Data.RequestModels.Core;
using RollsMary.Data.DataContext.CoreContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 查數易 -> 最近輸贏數
    /// LASTESTWINLOSS
    /// </summary>
    public class ExRptLatestWinLoss : BaseExcelReport, IExcelReport {

        public ExRptLatestWinLoss(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            DateTime? pStartDate = null;
            DateTime? pEndDate = null;
            string pChipType = "";
            DateTime? pStartDT = null;
            DateTime? pEndDT = null;
            string bSort = "";
            int bPageNum = 0;
            int bPageSize = 0;
            string _msg = String.Empty;

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pPlayType"] is string) pPlayType = __valCollect["pPlayType"].ToString();
            if (__valCollect["pChipType"] is string) pChipType = __valCollect["pChipType"].ToString();
            if (__valCollect["pStartDate"] is string) pStartDate = Utils.StringToDateTime(__valCollect["pStartDate"].ToString());
            if (__valCollect["pEndDate"] is string) pEndDate = Utils.StringToDateTime(__valCollect["pEndDate"].ToString());
            if (__valCollect["pStartDT"] is string) pStartDT = Utils.StringToDateTime(__valCollect["pStartDT"].ToString());
            if (__valCollect["pEndDT"] is string) pEndDT = Utils.StringToDateTime(__valCollect["pEndDT"].ToString());

            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pCurrCode"] is string) pCurrCode = __valCollect["pCurrCode"].ToString();
            if (__valCollect["bSort"] is string) bSort = __valCollect["bSort"].ToString();
            if (__valCollect["bPageSize"] is string) int.TryParse(__valCollect["bPageSize"].ToString(), out bPageSize);
            if (__valCollect["bPageNum"] is string) int.TryParse(__valCollect["bPageNum"].ToString(), out bPageNum);


            string _templatePath = __currDirectory + "ExcelTemplate\\ExRptLatestWinLoss.xlsx";// Server.MapPath("~/ExcelTemplate/RptRollChkSum.xlsx");

            try {
                ReportInfo _info = new ReportInfo();
                List<GetCustWinLossTranListResult> _dataList = new List<GetCustWinLossTranListResult>();
                _dataList = _info.GetCustWinLossTranList(pAgentCodeIn, pLineGrp, pStartDate, pEndDate, pPlayType, pChipType
                    , pLocation, pCompNo, pCurrCode, pStartDT, pEndDT, bSort, bPageSize, bPageNum, ref _msg).ToList();

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                int _startRow = 4;

                if (_dataList.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();


                    GetCurrListRt pRt = new GetCurrListRt() {
                        pCurrCode = "",
                        pLineGrp = "",
                        pToCurrCode = "HKD",
                        pYearMth = ""
                    };

                    CoreInfo _infoCore = new CoreInfo();
                    List<GetCurrListResult> result = _infoCore.GetCurrList(pRt, ref _msg);


                    foreach (var _i in _dataList) {
                        _ws.Cells["A" + _rowNumStr].Value = _i.wCompCName;
                        _ws.Cells["B" + _rowNumStr].Value = _i.wCustName;
                        _ws.Cells["C" + _rowNumStr].Value = _i.wCapitalRemark;
                        _ws.Cells["D" + _rowNumStr].Value = _i.wLeaveRemark;
                        _ws.Cells["E" + _rowNumStr].Value = _i.wRemark;
                        _ws.Cells["F" + _rowNumStr].Value = _i.wStartTime == null ? "" : _i.wStartTime.Value.ToString(ConstantString.STR_DATETIME);
                        _ws.Cells["G" + _rowNumStr].Value = _i.wEndTime == null ? "" : _i.wEndTime.Value.ToString(ConstantString.STR_DATETIME);
                        _ws.Cells["H" + _rowNumStr].Value = _i.wWinLossHKD / 10000;
                        _ws.Cells["I" + _rowNumStr].Value = _i.wPlayType;
                        _ws.Cells["J" + _rowNumStr].Value = _i.wRefNoBPlay;
                        _ws.Cells["K" + _rowNumStr].Value = _i.wRefNoATA;
                        _ws.Cells["L" + _rowNumStr].Value = _i.wIsOneToOneProgram == 'N' ? ' ' : _i.wIsOneToOneProgram;
                        _ws.Cells["M" + _rowNumStr].Value = _i.wOperateTranNo;
                        _ws.Cells["N" + _rowNumStr].Value = _i.wSecretPlay;
                        _ws.Cells["O" + _rowNumStr].Value = result.Where(x => x.wCurrCode == _i.wCurrCode).Select(x => x.wCName).FirstOrDefault() ?? string.Empty;
                        _ws.Cells["P" + _rowNumStr].Value = _i.wWinLoss / 10000;
                        _ws.Cells["Q" + _rowNumStr].Value = _i.wCustRemark;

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