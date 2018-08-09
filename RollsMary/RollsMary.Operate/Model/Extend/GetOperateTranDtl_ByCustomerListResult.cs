namespace RollsMary.Operate.OperateDbService {
    public partial class GetOperateTranDtl_ByCustomerListResult {
        public string wShowBtnContinue {
            get {
                return (wSeqNo == wLastSeqNo && wSectionNo == wLastSectionNo && wStatusOperate == "10") ? "Y" : "N";
            }
        }

        public string wGameStatus {
            get {
                // 開始
                if ((wStatusOperate == "2" && wStatusPlace == "2") ||
                     wStatusOperate == "3" || wStatusOperate == "5" || wStatusOperate == "7" || //要求修改佔成也顯示開始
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
    }
}
