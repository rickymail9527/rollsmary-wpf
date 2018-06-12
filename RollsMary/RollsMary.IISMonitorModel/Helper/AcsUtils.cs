namespace RollsMary.IISMonitorModel.Helper {
    public static class AcsUtils {
        /// <summary>
        /// 返回值pErrCode 正確，並且pMsg IS NULL Or = "OK",return true  else return false
        /// </summary>
        public static bool IsOutputMessageOK(string pMsg, int? pErrCode = 0) {
            if (pErrCode == null || pErrCode == 0) {
                if (string.IsNullOrEmpty(pMsg)) {
                    return true;
                } else if (pMsg.ToUpper() == "OK") {
                    return true;
                }
            }

            return false;
        }
    }
}
