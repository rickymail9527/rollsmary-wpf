using System;
using System.Collections.Generic;
using System.Linq;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Models.SMS {

    public class SMSTelbAgentDailySumModel {

        public System.Nullable<long> RowID { get; set; }

        public DateTime wDate { get; set; }

        public string wAgentCodeIn { get; set; }

        public string wAgentCode { get; set; }


        private string __wAgentCName;

        public string wAgentCName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentCName);
            }
            set {
                __wAgentCName = value;
            }
        }


        private string __wAgentEName;
        public string wAgentEName {
            get {
                return Utils.GetSMSMaskClientName(__wAgentEName);
            }
            set {
                __wAgentEName = value;
            }
        }

        public string wAgentWrittenLang { get; set; }

        public string wCustomerID { get; set; }

        private string __wCustCName;

        public string wCustCName {
            get {
                return Utils.GetSMSMaskClientName(__wCustCName, true);
            }
            set {
                __wCustCName = value;
            }
        }


        private string __wCustEName;
        public string wCustEName {
            get {
                return Utils.GetSMSMaskClientName(__wCustEName, true);
            }
            set {
                __wCustEName = value;
            }
        }

        public string wTelebetCustNum { get; set; }

        public string wCurrCode { get; set; }

        public System.Nullable<decimal> wTelbBPlayRatio { get; set; }

        public System.Nullable<decimal> wRollingAmt { get; set; }

        public System.Nullable<decimal> wWinLossAmt { get; set; }

        public string wAllDayTolRollingAmtStr {
            get {
                string _rtn = "";
                var _subDataList = wDataList.GroupBy(g => new { g.wCurrCode, g.wTelbBPlayRatio })
                                            .Select(cl => new {
                                                wCurrCode = cl.First().wCurrCode,
                                                wTelbBPlayRatio = cl.First().wTelbBPlayRatio,
                                                wTotRollingAmt = cl.Sum(c => c.wRollingAmt) ?? 0
                                            }).ToList();

                foreach (var item in _subDataList) {
                    //eg. HKD (86%): 32萬
                    _rtn = _rtn + item.wCurrCode + " (" + (item.wTelbBPlayRatio ?? 0).ToString(ConstantString.STR_PERCENT_FORMAT) + "): " + Lang.typeROLLING_Core + Func.FormatAmtWithBillionString(Func.GetValueByBase(item.wTotRollingAmt), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + "\r\n";
                }

                return _rtn;
            }
            set { wAllDayTolRollingAmtStr = value; }
        }

        public string wAllDayTolWinLossAmtStr {
            get {
                string _rtn = "";
                var _subDataList = wDataList.GroupBy(g => new { g.wCurrCode, g.wTelbBPlayRatio })
                                            .Select(cl => new {
                                                wCurrCode = cl.First().wCurrCode,
                                                wTelbBPlayRatio = cl.First().wTelbBPlayRatio,
                                                wTotWinLossAmt = cl.Sum(c => c.wWinLossAmt) ?? 0
                                            }).ToList();

                foreach (var item in _subDataList) {
                    string _upDownDetail = "";
                    if (item.wTotWinLossAmt > 0)
                        _upDownDetail = "<wtxtWin>";
                    else if (item.wTotWinLossAmt == 0)
                        _upDownDetail = "<wtxtDraw>";
                    else
                        _upDownDetail = "<wtxtLoss>";

                    //eg. HKD (86%): 上15萬點
                    _rtn = _rtn + item.wCurrCode + " (" + (item.wTelbBPlayRatio ?? 0).ToString(ConstantString.STR_PERCENT_FORMAT) + "): " + _upDownDetail + Func.FormatAmtWithBillionString(Func.GetValueByBase(item.wTotWinLossAmt), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + "<wtxtPoint> \r\n";
                }

                return _rtn;
            }
            set { wAllDayTolWinLossAmtStr = value; }
        }

        public List<SMSTelbAgentDailySumModel> wDataList { get; set; }

        public string wCustDetails {
            get {
                string _rtn = "";
                string _runningTelebetNum = "";
                int _count = 0;

                if (wDataList == null) {
                    return _rtn;
                }

                foreach (var item in wDataList) {
                    string _upDownDetail = "";
                    if (item.wWinLossAmt > 0)
                        _upDownDetail = "<wtxtWin>";
                    else if (item.wWinLossAmt == 0)
                        _upDownDetail = "<wtxtDraw>";
                    else
                        _upDownDetail = "<wtxtLoss>";

                    if (_runningTelebetNum != item.wTelebetCustNum) {
                        _count++;
                        _runningTelebetNum = item.wTelebetCustNum;
                        if (_count > 1) {
                            //For new line.
                            _rtn = _rtn + "\r\n";
                        }
                        //eg. 0001 陳小明 全日
                        _rtn = _rtn + item.wTelebetCustNum + " " + item.wCustCName + " " + Lang.global_txtAllDay + "\r\n";
                    }
                    //eg. HKD (86%): 上13萬點  轉碼16萬
                    _rtn = _rtn + item.wCurrCode + " (" + (item.wTelbBPlayRatio ?? 0).ToString(ConstantString.STR_PERCENT_FORMAT) + "): " + _upDownDetail + Func.FormatAmtWithBillionString(Func.GetValueByBase(item.wWinLossAmt), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + "<wtxtPoint> " + Lang.typeROLLING_Core + Func.FormatAmtWithBillionString(Func.GetValueByBase(item.wRollingAmt), wAgentWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + "\r\n";
                }
                return _rtn;
            }
            set { wCustDetails = value; }
        }
    }
}
