using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;

namespace RollsMary.Queue.Model {

    public class DailyExpModel {

        public DateTime wDate { get; set; }
        public string wSettleYearMth { get; set; }

        public string wSettleYearMthStr {
            get {
                string _rtn = "";
                //string _rtn = "<wtxtUp>" + Func.GetDayFormatByPeriod("201502") + ":";

                if (wSettleYearMth != "")
                    _rtn = "<wtxtUp>" + Func.GetDayFormatByPeriod(wSettleYearMth) + ":";                

                return _rtn;
            }

            set { wSettleYearMthStr = value; }
        }

        public string wAgentCodeIn { get; set; }

        public string wAgentCode { get; set; }

        public string wWrittenLang { get; set; }

        // 轉碼數
        public decimal wMonthlyRollAmt_HKD { get; set; }

        public decimal wMonthlyRollAmt_CNY { get; set; }

        public decimal wMonthlyRollAmt_PHP { get; set; }

        public decimal wMonthlyRollAmt_AUD { get; set; }

        public decimal wMonthlyRollAmt_KRW { get; set; }

        public decimal wMonthlyRollAmt_TWD { get; set; }

        public decimal wMonthlyRollAmt_USD { get; set; }

        public string wMonthlyRollAmtStr_HKD {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wMonthlyRollAmt_HKD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
            }
        }

        public string wMonthlyRollAmtStr_CNY {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wMonthlyRollAmt_CNY), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
            }
        }

        public string wMonthlyRollAmtStr_PHP {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wMonthlyRollAmt_PHP), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
            }
        }

        public string wMonthlyRollAmtStr_AUD {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wMonthlyRollAmt_AUD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
            }
        }

        public string wMonthlyRollAmtStr_KRW {
            get {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wMonthlyRollAmt_KRW), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
            }
        }

        public string wMonthlyRollAmtStr_TWD
        {
            get
            {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wMonthlyRollAmt_TWD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
            }
        }

        public string wMonthlyRollAmtStr_USD
        {
            get
            {
                return Func.FormatAmtWithBillionString(Func.GetValueByBase(wMonthlyRollAmt_USD), wWrittenLang, ConstantString.STR_AMT_FORMAT, 'Y');
            }
        }

        public string wRollAmt_Str {
            get {
                string _rtn = string.Empty;

                if (wMonthlyRollAmt_HKD > 0)
                    _rtn += "<wtxtHKD>: " + wMonthlyRollAmtStr_HKD + "\r\n";

                if (wMonthlyRollAmt_CNY > 0)
                    _rtn += "<wtxtCNY>: " + wMonthlyRollAmtStr_CNY + "\r\n";

                if (wMonthlyRollAmt_PHP > 0)
                    _rtn += "<wtxtPHP>: " + wMonthlyRollAmtStr_PHP + "\r\n";

                if (wMonthlyRollAmt_AUD > 0)
                    _rtn += "<wtxtAUD>: " + wMonthlyRollAmtStr_AUD + "\r\n";

                if (wMonthlyRollAmt_KRW > 0)
                    _rtn += "<wtxtKRW>: " + wMonthlyRollAmtStr_KRW + "\r\n";

                //if (wMonthlyRollAmt_TWD > 0)
                //    _rtn += "<wtxtTWD>: " + wMonthlyRollAmtStr_TWD + "\r\n";

                if (wMonthlyRollAmt_USD > 0)
                    _rtn += "<wtxtUSD>: " + wMonthlyRollAmtStr_USD + "\r\n";

                return _rtn;
            }
            set { wRollAmt_Str = value; }
        }

        public decimal wCMonthlyRollAmt { get; set; }

        public string wRollTotal {
            get {
                string _rtn = "1";

                if (wCMonthlyRollAmt < 100000000)
                    _rtn = "1";
                else if (wCMonthlyRollAmt < 300000000)
                    _rtn = "3";
                else if (wCMonthlyRollAmt < 600000000)
                    _rtn = "6";
                else if (wCMonthlyRollAmt < 1000000000)
                    _rtn = "10";
                else
                    _rtn = "15";

                return _rtn;
            }

            set { wRollTotal = value; }
        }

        public string wAccountTypeStr {
            get {
                string _rtn = string.Empty;

                if (wCMonthlyRollAmt < 100000000)
                    _rtn = (wWrittenLang == "ENG") ? ("<wtxtLevelUpStart> <wtxtAccountType3> <wtxtMthTotalRollStr>" + wRollTotal + " <wtxtLevelUpEnd>") : ("<wtxtMthTotalRollStr>" + wRollTotal + "<wtxtLevelUpStart><wtxtAccountType3><wtxtLevelUpEnd>");
                else if (wCMonthlyRollAmt < 300000000)
                    _rtn = (wWrittenLang == "ENG") ? ("<wtxtLevelUpStart> <wtxtAccountType4> <wtxtMthTotalRollStr>" + wRollTotal + " <wtxtLevelUpEnd>") : ("<wtxtMthTotalRollStr>" + wRollTotal + "<wtxtLevelUpStart><wtxtAccountType4><wtxtLevelUpEnd>");
                else if (wCMonthlyRollAmt < 600000000)
                    _rtn = (wWrittenLang == "ENG") ? ("<wtxtLevelUpStart> <wtxtAccountType5> <wtxtMthTotalRollStr>" + wRollTotal + " <wtxtLevelUpEnd>") : ("<wtxtMthTotalRollStr>" + wRollTotal + "<wtxtLevelUpStart><wtxtAccountType5><wtxtLevelUpEnd>");
                else if (wCMonthlyRollAmt < 1000000000)
                    _rtn = (wWrittenLang == "ENG") ? ("<wtxtLevelUpStart> <wtxtAccountType6> <wtxtMthTotalRollStr>" + wRollTotal + " <wtxtLevelUpEnd>") : ("<wtxtMthTotalRollStr>" + wRollTotal + "<wtxtLevelUpStart><wtxtAccountType6><wtxtLevelUpEnd>");
                else if (wCMonthlyRollAmt > 150000000)
                    _rtn = (wWrittenLang == "ENG") ? ("<wtxtLevelKeepStart> <wtxtMthTotalRollStr> " + wRollTotal + "<wtxtLevelKeepEnd>") : ("<wtxtMthTotalRollStr>" + wRollTotal + "<wtxtLevelKeepEnd>");
                else 
                    _rtn = (wWrittenLang == "ENG") ? ("<wtxtLevelUpStart> <wtxtAccountType7> <wtxtMthTotalRollStr> " + wRollTotal + " <wtxtLevelUpEnd>") : ("<wtxtMthTotalRollStr>" + wRollTotal + "<wtxtLevelUpStart><wtxtAccountType7><wtxtLevelUpEnd>");

                return _rtn;
            }
            set { wAccountTypeStr = value; }
        }


        // 積分
        public decimal wPointHKD_Share { get; set; }

        public decimal wPointHKD_NonShare { get; set; }

        public decimal wPointCNY_Share { get; set; }

        public decimal wPointCNY_NonShare { get; set; }

        public decimal wPointAUD { get; set; }

        public decimal wPointPHP { get; set; }

        public string wMonthlyPointStr {
            get {
                string _rtn = string.Empty;

                if (wPointHKD_Share > 0 ||
                    wPointHKD_NonShare > 0 ||
                    wPointCNY_Share > 0 ||
                    wPointCNY_NonShare > 0 ||
                    wPointAUD > 0 ||
                    wPointPHP > 0 ) {

                    if (!string.IsNullOrEmpty(wSettleYearMthStr))
                        _rtn = "\r\n" + wSettleYearMthStr;

                    _rtn += "\r\n<wtxtMonthPoint>:";

                    if (wPointHKD_Share > 0)
                        _rtn += (_rtn != "" ? "\r\n" : "") + "<wtxtHKD>(<wtxtShare>): " + wPointHKD_Share.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtPoint>";

                    if (wPointHKD_NonShare > 0)
                        _rtn += (_rtn != "" ? "\r\n" : "") + "<wtxtHKD>(<wtxtNonShare>): " + wPointHKD_NonShare.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtPoint>";

                    if (wPointCNY_Share > 0)
                        _rtn += (_rtn != "" ? "\r\n" : "") + "<wtxtCNY>(<wtxtShare>): " + wPointCNY_Share.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtPoint>";

                    if (wPointCNY_NonShare > 0)
                        _rtn += (_rtn != "" ? "\r\n" : "") + "<wtxtCNY>(<wtxtNonShare>): " + wPointCNY_NonShare.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtPoint>";

                    if (wPointPHP > 0)
                        _rtn += (_rtn != "" ? "\r\n" : "") + "<wtxtPHP>: " + wPointPHP.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtPoint>";

                    if (wPointAUD > 0)
                        _rtn += (_rtn != "" ? "\r\n" : "") + "<wtxtAUD>: " + wPointAUD.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtPoint>";
                }

                return _rtn;
            }
            set { wMonthlyPointStr = value; }
        }


        // 消費數
        public decimal wExpHKD_Share { get; set; }

        public decimal wExpHKD_NonShare { get; set; }

        public decimal wExpCNY_Share { get; set; }

        public decimal wExpCNY_NonShare { get; set; }

        public decimal wExpAUD { get; set; }

        public decimal wExpPHP { get; set; }

        public decimal wExpKRW { get; set; }

        // 卡消費
        public decimal wExpCard { get; set; }

        // 前累欠費
        public decimal wBfExpHKD { get; set; }

        public decimal wBfExpCNY { get; set; }

        public decimal wBfExpAUD { get; set; }

        public decimal wBfExpPHP { get; set; }

        public decimal wBfExpKRW { get; set; }

        public string wMonthlyExpStr {
            get {
                string _rtn = string.Empty;

                if (wExpHKD_Share > 0 ||
                    wExpHKD_NonShare > 0 ||
                    wExpCNY_Share > 0 ||
                    wExpCNY_NonShare > 0 ||
                    wExpAUD > 0 ||
                    wExpPHP > 0 ||
                    wExpKRW > 0 ||

                    wExpCard > 0 ||

                    wBfExpHKD > 0 ||
                    wBfExpCNY > 0 ||
                    wBfExpAUD > 0 ||
                    wBfExpPHP > 0 ||
                    wBfExpKRW > 0 ) {

                    _rtn = "\r\n<wtxtMonthExp>:";

                    // 消費
                    if (wExpHKD_Share > 0)
                        _rtn += (_rtn != "" ? "\r\n" : "") + "<wtxtHKD>(<wtxtShare>): " + wExpHKD_Share.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtDollar>";

                    if (wExpHKD_NonShare > 0)
                        _rtn += (_rtn != "" ? "\r\n" : "") + "<wtxtHKD>(<wtxtNonShare>): " + wExpHKD_NonShare.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtDollar>";

                    if (wExpCNY_Share > 0)
                        _rtn += (_rtn != "" ? "\r\n" : "") + "<wtxtCNY>(<wtxtShare>): " + wExpCNY_Share.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtDollar>";

                    if (wExpCNY_NonShare > 0)
                        _rtn += (_rtn != "" ? "\r\n" : "") + "<wtxtCNY>(<wtxtNonShare>): " + wExpCNY_NonShare.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtDollar>";

                    if (wExpPHP > 0)
                        _rtn += (_rtn != "" ? "\r\n" : "") + "<wtxtPHP>: " + wExpPHP.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtDollar>";

                    if (wExpAUD > 0)
                        _rtn += (_rtn != "" ? "\r\n" : "") + "<wtxtAUD>: " + wExpAUD.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtDollar>";

                    if (wExpKRW > 0)
                        _rtn += (_rtn != "" ? "\r\n" : "") + "<wtxtKRW>: " + wExpKRW.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtDollar>";

                    // 卡消費
                    if (wExpCard > 0)
                        _rtn += (_rtn != "" ? "\r\n" : "") + "<wtxtCardExp>: " + wExpCard.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtDollar>";


                    // 前累欠費
                    if (wBfExpHKD > 0)
                        _rtn += (_rtn != "" ? "\r\n" : "") + "<wtxtHKD_BFExpense>: " + wBfExpHKD.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtDollar>";

                    if (wBfExpCNY > 0)
                        _rtn += (_rtn != "" ? "\r\n" : "") + "<wtxtCNY_BFExpense>: " + wBfExpCNY.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtDollar>";

                    if (wBfExpPHP > 0)
                        _rtn += (_rtn != "" ? "\r\n" : "") + "<wtxtPHP_BFExpense>: " + wBfExpPHP.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtDollar>";

                    if (wBfExpAUD > 0)
                        _rtn += (_rtn != "" ? "\r\n" : "") + "<wtxtAUD_BFExpense>: " + wBfExpAUD.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtDollar>";

                    if (wBfExpKRW > 0)
                        _rtn += (_rtn != "" ? "\r\n" : "") + "<wtxtKRW_BFExpense>: " + wBfExpKRW.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtDollar>";
                }

                return _rtn;
            }
            set { wMonthlyExpStr = value; }
        }

        // 全球結算後積分結餘
        public string wTotalSettlePointStr { get; set; }
    }
}