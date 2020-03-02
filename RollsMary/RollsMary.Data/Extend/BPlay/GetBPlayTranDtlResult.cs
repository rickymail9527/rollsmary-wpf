using System;
using System.Linq;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.BPlayDataContext {

    public partial class GetBPlayTranDtlResult {
        private bool _wIsOneTime = false;
        private long _wTelbRowId = -1;
        private decimal _wTelbOrgRolling = 0;
        private string _wShowBtnEdit = "Y";
        private decimal _wMaxIOUHoldAmtTemp = 0;
        private long _PitTranRequestRID = 0;

        [DataMember]
        public bool wIsOneTime {
            get {
                return _wIsOneTime;
            }

            set {
                _wIsOneTime = value;
            }
        }

        [DataMember]
        public decimal wTelbOrgRolling {
            get {
                return _wTelbOrgRolling;
            }

            set {
                _wTelbOrgRolling = value;
            }
        }

        [DataMember]
        public long wTelbRowId {
            get {
                return _wTelbRowId;
            }

            set {
                _wTelbRowId = value;
            }
        }

        [DataMember]
        public string wShowBtnContinue {
            get {
                return (wSeqNo == wLastSeqNo && wStatusBPlay == "10") ? "Y" : "N";
            }
            set { }
        }
          
        [DataMember]
        public string wShowBtnGameStartSMS {
            get {
                string[] _includeStatus = { "2", "3", "4", "5", "6" };
                return _includeStatus.Contains(wStatusBPlay) ? "Y" : "N";
            }
            set { }
        }

        [DataMember]
        public string wGameStatus {
            get {
                // 開始
                if ((wStatusBPlay == "2" && wStatusPlace == "2") ||
                     wStatusBPlay == "3" || wStatusBPlay == "5" ||
                    ((wStatusBPlay == "4" || wStatusBPlay == "6") && wStatusPlace == "1")) {
                    return "1";
                } //取消
                else if ((wStatusBPlay == "4" && wStatusPlace == "2") || wStatusBPlay == "9") {
                    return "3";
                } // 離場
                else if ((wStatusBPlay == "6" && wStatusPlace == "2") || wStatusBPlay == "10") {
                    return "4";
                } // 結算
                else if (wStatusBPlay == "11") {
                    return "5";
                }
                else { // 停止
                    return "2";
                }
            }
            set { }
        }

        [DataMember]
        public decimal wCapitalHKD {
            get {
                decimal _capitalHKD = wCapital * ((wCapitalFxRate == 0) ? 1 : wCapitalFxRate)
                                               * ((wCustFxRate == 0) ? 1 : wCustFxRate)
                                               / (((wCapitalFxRateDiv ?? 0) == 0) ? 1 : (wCapitalFxRateDiv ?? 0))
                                               / (((wCustFxRateDiv ?? 0) == 0) ? 1 : (wCustFxRateDiv ?? 0))
                                               //* wMutiplyPercentage / 100
                                               / 10000;
                return Math.Round(_capitalHKD, 4);
            }
            set { }
        }

        [DataMember]
        public decimal wRealCapitalHKD {
            get {
                decimal _capitalHKD = wCapital * ((wCapitalFxRate == 0) ? 1 : wCapitalFxRate)
                                               * ((wCustFxRate == 0) ? 1 : wCustFxRate)
                                               / (((wCapitalFxRateDiv ?? 0) == 0) ? 1 : (wCapitalFxRateDiv ?? 0))
                                               / (((wCustFxRateDiv ?? 0) == 0) ? 1 : (wCustFxRateDiv ?? 0));
                //* wMutiplyPercentage / 100
                /// 10000;
                return Math.Round(_capitalHKD, 4);
            }
            set { }
        }

        [DataMember]
        public decimal wMaxIOUHoldAmtTemp {
            get {
                return _wMaxIOUHoldAmtTemp;
            }

            set {
                _wMaxIOUHoldAmtTemp = value;
            }
        }

        [DataMember]
        public long PitTranRequestRID {
            get {
                return _PitTranRequestRID;
            }

            set {
                _PitTranRequestRID = value;
            }
        }
    }
}