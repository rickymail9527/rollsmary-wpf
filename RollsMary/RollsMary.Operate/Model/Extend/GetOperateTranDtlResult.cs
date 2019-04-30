using System;
using System.Linq;

namespace RollsMary.Operate.OperateDbService {
    public partial class GetOperateTranDtlResult {
        public string wShowBtnContinue {
            get {
                return (wSeqNo == wLastSeqNo && wStatusOperate == "10") ? "Y" : "N";
            }
        }
        public string wShowBtnGameStartSMS {
            get {
                string[] _includeStatus = { "2", "3", "4", "5", "6" };
                return _includeStatus.Contains(wStatusOperate) ? "Y" : "N";
            }
        }
        public string wGameStatus {
            get {
                // 開始
                if ((wStatusOperate == "2" && wStatusPlace == "2") ||
                     wStatusOperate == "3" || wStatusOperate == "5" ||
                    ((wStatusOperate == "4" || wStatusOperate == "6") && wStatusPlace == "1")) {
                    return "1";
                } //取消
                else if ((wStatusOperate == "4" && wStatusPlace == "2") || wStatusOperate == "9") {
                    return "3";
                } // 離場
                else if ((wStatusOperate == "6" && wStatusPlace == "2") || wStatusOperate == "10") {
                    return "4";
                } // 結算
                else if (wStatusOperate == "11") {
                    return "5";
                } else { // 停止
                    return "2";
                }
            }
        }
        public decimal wCapitalHKD {
            get {
                decimal _capitalHKD = wCapital * ((wCapitalFxRate == 0) ? 1 : wCapitalFxRate)
                                               * ((wCustFxRate == 0) ? 1 : wCustFxRate)
                                               / (((wCapitalFxRateDiv ?? 0) == 0) ? 1 : (wCapitalFxRateDiv ?? 0))
                                               / (((wCustFxRateDiv ?? 0) == 0) ? 1 : (wCustFxRateDiv ?? 0))
                                               * wMutiplyPercentage / 100
                                               / 10000;
                return Math.Round(_capitalHKD, 4);
            }
        }

        private decimal? __wCurSectionRollingWithNull;
        public decimal? wCurSectionRollingWithNull {
            get { return __wCurSectionRollingWithNull; }
            set {
                __wCurSectionRollingWithNull = value;
                RaisePropertyChanged("wCurSectionRollingWithNull");
            }
        }

        /// <summary>
        /// 判斷場館是否為太陽城館
        /// </summary>
        public int wHavePlaceStaff;





    }
}
