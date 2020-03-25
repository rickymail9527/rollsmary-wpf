using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.SUNERP.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    /// <summary>
    /// 黑名單管理報表
    /// </summary>
    class ExRptBlackListReport : BaseExcelReport, IExcelReport {

        public ExRptBlackListReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pBlackListName = "";
            string pBlackListTransliterate = "";
            string pNationality = "";
            DateTime? pBeginBirthDate = null;
            DateTime? pEndBirthDate = null;
            string pIDTypeName = "";
            string pIDNo = "";
            DateTime? pProhibitBeginDate = null;
            DateTime? pProhibitEndDate = null;
            string pBlackListType = "";

            if (__valCollect["pBlackListName"] is string) pBlackListName = __valCollect["pBlackListName"].ToString();
            if (__valCollect["pBlackListTransliterate"] is string) pBlackListTransliterate = __valCollect["pBlackListTransliterate"].ToString();
            if (__valCollect["pNationality"] is string) pNationality = __valCollect["pNationality"].ToString();
            if (__valCollect["pBeginBirthDate"] is string) pBeginBirthDate = Utils.StringToDateTime(__valCollect["pBeginBirthDate"].ToString());
            if (__valCollect["pEndBirthDate"] is string) pEndBirthDate = Utils.StringToDateTime(__valCollect["pEndBirthDate"].ToString());
            if (__valCollect["pIDTypeName"] is string) pIDTypeName = __valCollect["pIDTypeName"].ToString();
            if (__valCollect["pIDNo"] is string) pIDNo = __valCollect["pIDNo"].ToString();
            if (__valCollect["pProhibitBeginDate"] is string) pProhibitBeginDate = Utils.StringToDateTime(__valCollect["pProhibitBeginDate"].ToString());
            if (__valCollect["pProhibitEndDate"] is string) pProhibitEndDate = Utils.StringToDateTime(__valCollect["pProhibitEndDate"].ToString());
            if (__valCollect["pBlackListType"] is string) pBlackListType = __valCollect["pBlackListType"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptBlackList.xlsx";

            try {
                //wcf start
                var rptInfo = new ReportInfo();
                List<GetRptBlackListByFilterResult> _allLst = rptInfo.GetVwBlackListByFilter(pBlackListName, pBlackListTransliterate, pNationality, pBeginBirthDate,
                    pEndBirthDate, pIDTypeName, pIDNo, pBlackListType, pProhibitBeginDate, pProhibitEndDate);

                if (pCompNo == 0)
                    pCompaniesStr = Lang.typeCompAll;
                else {
                    pCompaniesStr = rptInfo.GetRptFnCompaniesStr(pLocation, String.Empty, pCompNo);
                }

                Dictionary<string, string> dicLogTransferType = new Dictionary<string, string>();


                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                //_tempWS.Cells["B2"].Value = (pAgentCode != "") ? pAgentCode : Lang.global_txtAll;
                //_tempWS.Cells["B3"].Value = pCompaniesStr;
                //_tempWS.Cells["B4"].Value = (pFDate == null && pTDate == null) ? Lang.global_txtAll : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE) + " " + Lang.global_txtTo + " " + pTDate.Value.ToString(ConstantString.STR_DATEMINUTE);
                //_tempWS.Cells["H2"].Value = string.IsNullOrWhiteSpace(pLogTransferType) ? Lang.global_txtAll : LogTransferTypeOptLst.Options.Where(w => w.Key == pLogTransferType).FirstOrDefault()?.Title;
                //_tempWS.Cells["R3"].Value = __compMainName;
                //_tempWS.Cells["R4"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);


                if (_allLst == null || _allLst.Count == 0) {
                    _tempWS.Cells["A2"].Value = Lang.txtMsgNoRecord;
                } else {
                    string _rowNumStr = "2";
                    int _rowNum = 2;
                    foreach (var item in _allLst) {
                        _tempWS.Cells["A" + _rowNumStr].Value = item.BlackListName;//黑名單名稱
                        _tempWS.Cells["B" + _rowNumStr].Value = item.BlackListTransliterate;//譯音
                        _tempWS.Cells["C" + _rowNumStr].Value = item.wCountryName;//國籍
                        _tempWS.Cells["D" + _rowNumStr].Value = item.BirthDate == null ? "" : item.BirthDate.Value.ToString(ConstantString.STR_DATE);//出生日期
                        _tempWS.Cells["E" + _rowNumStr].Value = AgentStatusLst.Options.Where(q => q.Key == item.RecStatus + "").FirstOrDefault()?.Title;//狀態
                        _tempWS.Cells["F" + _rowNumStr].Value = item.IDTypeName;//證件類別
                        _tempWS.Cells["G" + _rowNumStr].Value = item.IDNo;//證件編號
                        _tempWS.Cells["H" + _rowNumStr].Value = string.IsNullOrWhiteSpace(item.BlackListType) ? "" : LogBlackListTypeOptLst.Options.Where(w => w.Key == item.BlackListType).FirstOrDefault()?.Title; ;//黑名單類型
                        _tempWS.Cells["I" + _rowNumStr].Value = item.wCName;//場館
                        //禁止期限， 2099-12-31顯示爲永久
                       string _ProhibitEndDateStr = (item.ProhibitEndDate == null) ? "" : ((DateTime)item.ProhibitEndDate).ToString(ConstantString.STR_DATE);
                        if (_ProhibitEndDateStr != "") {
                            _ProhibitEndDateStr = (_ProhibitEndDateStr == ConstantString.STR_VALID_DATE_PERMANENT) ? Lang.DatePermanent : _ProhibitEndDateStr;
                        }
                        _tempWS.Cells["J" + _rowNumStr].Value = _ProhibitEndDateStr;//禁止期限
                        _tempWS.Cells["K" + _rowNumStr].Value = item.wUpdCName;//經手人
                        _tempWS.Cells["L" + _rowNumStr].Value = item.Remark;//備註
                        _tempWS.Cells["M" + _rowNumStr].Value = item.UpdDT.ToString(ConstantString.STR_DATEMINUTE);  //更新日期 
                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                //  Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
