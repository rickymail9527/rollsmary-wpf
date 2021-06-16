using System;
using System.Linq;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.ForeignDataContext {

    public partial class GetForeignTranDtl_ByRefNoResult {
        
        [DataMember]
        public string wGameStatus {
            get {
                // 開始
                if ((wStatusForeign == "2" && wStatusPlace == '2') ||
                     wStatusForeign == "3" || wStatusForeign == "5" ||
                    ((wStatusForeign == "4" || wStatusForeign == "6") && wStatusPlace == '1')) {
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
                }
                else { // 停止
                    return "2";
                }
            }
            set { }
        }
    }
}