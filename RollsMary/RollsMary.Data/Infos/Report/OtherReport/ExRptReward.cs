using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Net;
using GemBox.Spreadsheet;
using Newtonsoft.Json;
using RollsMary.Share;
using RollsMary.Share.Resources;
using RollsMary.Data.Extension;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    ///61. 上/下數 > 場面管理 > 獎勵
    /// Export61RptReward
    /// </summary>
    public class ExRptReward : BaseExcelReport, IExcelReport {

        public ExRptReward(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["bUsrId"] is string) bUsrId = __valCollect["bUsrId"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());

            string _templatePath = __currDirectory + "ExcelTemplate\\RptWinLossReward.xlsx"; //  Server.MapPath("~/ExcelTemplate/RptWinLossReward.xlsx");

            try {
                //*wcf start
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                int _startRow = 4;

                string _rtn = string.Empty;
                string _param = "?action=getRating&data={%22wDateIn%22:%22" + pFDate.Value.ToString(ConstantString.STR_DATE) + "%22,%22wDateOut%22:%22" + pTDate.Value.ToString(ConstantString.STR_DATE) + "%22";
                _param += string.IsNullOrEmpty(bUsrId) ? "}" : ",%22wUserID%22:%22" + bUsrId + "%22}";

                WebClient _webClient = new WebClient();
                ServicePointManager.ServerCertificateValidationCallback = delegate { return true; };
                ServicePointManager.SecurityProtocol = SecurityProtocolType.Ssl3;

                string _url = AcsUtils.GetWebConfigValue("RouteListURL") + _param;
                _rtn = _webClient.DownloadString(_url);
                _webClient.Dispose();

                List<WinLossReward> _lst = new List<WinLossReward>();
                if (_rtn.Contains("\"wSessionToken\":null")) {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgErrFailedLoadingData;
                }
                else {
                    int first = _rtn.IndexOf("[");
                    int last = _rtn.LastIndexOf("]");
                    string _wRatingStr = _rtn.Substring(first, last - first + "]".Length);
                    _wRatingStr = _wRatingStr.Replace("\\", "\"");
                    _lst = JsonConvert.DeserializeObject<List<WinLossReward>>(_wRatingStr);
                }

                //獎勵名單
                _ws.Cells["A2"].Value = Lang.wDate + ": " + Lang.txtFr + " " + pFDate.Value.ToString(ConstantString.STR_DATE) + Lang.global_txtTo + " " + pTDate.Value.ToString(ConstantString.STR_DATE);

                if (_lst.Count > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    decimal _amtBase = 10000;

                    int _i = 0;
                    foreach (var item in _lst) {
                        _i++;
                        _ws.Cells["A" + _rowNumStr].Value = item.wUserId;
                        _ws.Cells["B" + _rowNumStr].Value = item.wTotalBet / _amtBase;
                        _ws.Cells["C" + _rowNumStr].Value = item.wTotalWinLose / _amtBase;
                        _ws.Cells["D" + _rowNumStr].Value = BuildRewardStr(item.wTotalBet, item.wTotalWinLose);

                        _ws.Cells["B" + _rowNumStr].Style.NumberFormat = _ws.Cells["C" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                }
                else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
                //end wcf */
            }
            catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);//  Response.Write(ex.Message);
            }
            return __streamArr;
        }
    }
}