using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {
    public class CRMPointsTradingPaymentStatusOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static CRMPointsTradingPaymentStatusOptLst() {
            List<Option> list = new List<Option>();
            foreach (mCRMLookupModel m in SysInfo.mCRMDBLookup.Where(x => x.wType.Equals("POINTS_TRADING_HISTORY_STATUS") && x.wStatus == 'A'))
                __lst.Add(new Option { Key = m.wCode, Title = m.wTitle });

            __lstAll = __lst;
            __lstAll.Insert(0, new Option { Title = string.Empty, Key = "0" });
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> OptionsAll { get { return __lstAll; } }
    }

}
