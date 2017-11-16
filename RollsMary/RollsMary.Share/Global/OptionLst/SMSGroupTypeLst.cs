using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class SMSGroupTypeLst {
        private static List<Option> __lst_Agent = new List<Option>();
        private static List<Option> __lst_Cust = new List<Option>();

        public static List<Option> Options_Agent {
            get {
                if (SysInfo.mLookup.Count > 0 && __lst_Agent.Count == 0) {
                    __lst_Agent = Func.Get_ValueSource("SMSTYPE_AGENT", false);

                    foreach (var item in __lst_Agent) {
                        item.Title = Utils.GetLangByKey("type_" + item.Key);
                    }
                }
                return __lst_Agent;
            }
        }

        public static List<Option> Options_Cust {
            get {
                if (SysInfo.mLookup.Count > 0 && __lst_Cust.Count == 0) {
                    __lst_Cust = Func.Get_ValueSource("SMSTYPE_CUST", false);

                    foreach (var item in __lst_Cust) {
                        item.Title = Utils.GetLangByKey("type_" + item.Key );
                    }
                }
                return __lst_Cust;
            }
        }
    }
}