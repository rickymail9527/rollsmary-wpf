using System.Collections.Generic;
using RollsMary.Share.Models;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {
    public class RemittanceLocationLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();
        
        static RemittanceLocationLst() {
            List<Option> list = new List<Option>();
            foreach (mLookupModel m in SysInfo.mLookup.Where(x => x.wType.Equals("REMIT_LOC")).OrderBy(x => x.wDescr))
                __lst.Add(new Option { Key = m.wCode.ToString(), Title = m.wTitle});
            
            __lstAll = __lst;
            __lstAll.Insert(0, new Option { Title = string.Empty, Key = string.Empty });
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> OptionsAll { get { return __lstAll; } }
    }



}