using System.Collections.Generic;
using RollsMary.Share.Models;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {
    public class CRMContactMethodLst
    {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();
        
        static CRMContactMethodLst() {
            List<Option> list = new List<Option>();
            foreach (mLookupModel m in SysInfo.mLookup.Where(x => x.wType.Equals("CONTACT_METHOD")))
                list.Add(new Option { Key = m.wCode, Title = m.wTitle });
            __lst = list;
            __lstAll = __lst;
            //__lstAll.Insert(0, new Option { Title = string.Empty, Key = " " });
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> OptionsAll { get { return __lstAll; } }
    }



}
