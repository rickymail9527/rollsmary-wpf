using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class MDChartAccountStructureSelectTypeLst {
        private static List<Option> __lst = new List<Option>();

        static MDChartAccountStructureSelectTypeLst() {
            __lst.Add(new Option() { Key = MDChartAccountStructureCount.AGENT.ToString(), Title = Lang.global_txtCountAgent });
            __lst.Add(new Option() { Key = MDChartAccountStructureCount.ROLLTRAN.ToString(), Title = Lang.global_txtCountRollTran });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}