using RollsMary.Data;
using System;
using RollsMary.Wcf.ResponseModels;

namespace RollsMary.Wcf.Helpers {

    public class Util {

        public static string GetWebConfigValue(string pName) {
            string _rtn = string.Empty;
            if (System.Configuration.ConfigurationManager.AppSettings[pName] != null) {
                _rtn = System.Configuration.ConfigurationManager.AppSettings[pName].ToString();
            }

            return _rtn;
        }

        public static string GetWebConfigValue(string pName, string pDefault) {
            try {
                string _rtn = GetWebConfigValue(pName);
                if (!string.IsNullOrEmpty(_rtn)) {
                    return _rtn;
                }
            }
            catch (Exception ex) {
                AcsUtils.WriteEvtLog(string.Empty, "GetWebConfigValue", ex);
            }
            return pDefault;
        }

        public static void UpdateSetBaseRpReturn(SetBaseRp pRt) {
            if (pRt.ReturnRowIDList != null && pRt.ReturnRowIDList.Count > 0) {
                pRt.ReturnRowID = pRt.ReturnRowIDList[0];
            }
            else if (pRt.ReturnRowID != 0) {
                pRt.ReturnRowIDList = new System.Collections.Generic.List<long>();
                pRt.ReturnRowIDList.Add(pRt.ReturnRowID);
            }
        }
    }
}