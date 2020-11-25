using System;
using System.Linq;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.ForeignDataContext {

    public partial class GetForeignTranDtlResult {

        [DataMember]
        public string wShowBtnContinue {
            get {
                return (wSeqNo == wLastSeqNo && wStatusForeign == "10") ? "Y" : "N";
            }
            set { }
        }

        [DataMember]
        public string wShowBtnGameStartSMS {
            get {
                string[] _includeStatus = { "2", "3", "4", "5", "6" };
                return _includeStatus.Contains(wStatusForeign) ? "Y" : "N";
            }
            set { }
        }

        [DataMember]
        public string wGameStatus {
            get {
                // 開始
                if ((wStatusForeign == "2" && wStatusPlace == '2') ||
                     wStatusForeign == "3" || wStatusForeign == "5" ||
                    ((wStatusForeign == "4" || wStatusForeign == "6") && wStatusPlace == '1') ||
                    wStatusForeign == "12") {
                    return "1";
                } //取消
                else if ((wStatusForeign == "4" && wStatusPlace == '2') || wStatusForeign == "9") {
                    return "3";
                } // 離場
                else if ((wStatusForeign == "6" && wStatusPlace == '2') || wStatusForeign == "10") {
                    return "4";
                } // 結算
                else if (wStatusForeign == "11") {
                    return "5";
                } else { // 停止
                    return "2";
                }
            }
            set { }
        }

        private bool _IsSmsEnabled = false;

        [DataMember]
        public bool IsSmsEnabled {
            get {
                return _IsSmsEnabled;
            }
            set { _IsSmsEnabled = value; }
        }


        private string _RecordState = "N";

        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }
    }
}