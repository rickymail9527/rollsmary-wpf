using RollsMary.Share.Global.Constants;
using System;

namespace RollsMary.Queue.Model {
    public class DailyExpModelV3 {
        public DateTime wDate { get; set; }
        public string wSettleYearMth { get; set; }
        public string wAgentCodeIn { get; set; }
        public string wAgentCode { get; set; }
        public string wWrittenLang { get; set; }
        public string wAccountType { get; set; }
        //消費數
        public decimal wExpHKD_SUM { get; set; }
        public decimal wExpHKD_STAY { get; set; }
        public decimal wExpHKD_TRAVEL { get; set; }
        public decimal wExpHKD_DINE { get; set; }
        public decimal wExpHKD_ENTERTAINMENT { get; set; }
        public decimal wExpHKD_SHOPPING { get; set; }
        public decimal wExpHKD_OHTER { get; set; }
        public decimal wBfExpHKD { get; set; }
        public decimal wBfExpCardHKD { get; set; }
        //積分結餘
        public decimal wPointHKD_Share { get; set; }
        public decimal wPointHKD_NonShare { get; set; }
        public string wAccountTypeName {
            get {
                string rtnStr = "";
                if (!string.IsNullOrWhiteSpace(wAccountType)) {
                    rtnStr = "<wtxtAccountType_" + wAccountType + ">";
                }
                return rtnStr;
                //return RollsMary.Share.Global.OptionLst.AgentAccountTypeLst.Options_All.Where(w => w.Key == wAccountType).FirstOrDefault()?.Title;
            }
        }
        public string wExpHKD_SUM_Str {
            get {
                return wExpHKD_SUM.ToString(ConstantString.STR_AMT_FORMAT);
            }
        }
        public string wExpHKD_STAY_Str {
            get {
                return wExpHKD_STAY.ToString(ConstantString.STR_AMT_FORMAT);
            }
        }
        public string wExpHKD_TRAVEL_Str {
            get {
                return wExpHKD_TRAVEL.ToString(ConstantString.STR_AMT_FORMAT);
            }
        }
        public string wExpHKD_DINE_Str {
            get {
                return wExpHKD_DINE.ToString(ConstantString.STR_AMT_FORMAT);
            }
        }
        public string wExpHKD_ENTERTAINMENT_Str {
            get {
                return wExpHKD_ENTERTAINMENT.ToString(ConstantString.STR_AMT_FORMAT);
            }
        }
        public string wExpHKD_SHOPPING_Str {
            get {
                return wExpHKD_SHOPPING.ToString(ConstantString.STR_AMT_FORMAT);
            }
        }
        public string wExpHKD_OHTER_Str {
            get {
                return wExpHKD_OHTER.ToString(ConstantString.STR_AMT_FORMAT);
            }
        }
        public string wBfExpHKD_Str {
            get {
                return wBfExpHKD.ToString(ConstantString.STR_AMT_FORMAT);
            }
        }
        public string wBfExpCardHKD_Str {
            get {
                return wBfExpCardHKD.ToString(ConstantString.STR_AMT_FORMAT);
            }
        }

        public string wTotalSettlePointStr {
            get {
                string _rtn = string.Empty;

                if (wPointHKD_Share != 0) {
                    _rtn += "\r\n<wtxtShareHKD>: " + wPointHKD_Share.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtPoint>";
                }

                if (wPointHKD_NonShare != 0) {
                    _rtn += "\r\n<wtxtNoShareHKD>: " + wPointHKD_NonShare.ToString(ConstantString.STR_AMT_FORMAT) + "<wtxtPoint>";
                }

                if (_rtn != string.Empty) {
                    _rtn = "\r\n<wtxtTotalSettlePoint>:" + _rtn;
                }
                return _rtn;
            }
        }
    }
}
