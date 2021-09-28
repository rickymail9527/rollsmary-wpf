using System.Collections.Generic;
using RollsMary.Share.Models;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {
    public class CRMFeelLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();
        
        static CRMFeelLst() {
            List<Option> list = new List<Option>();
            foreach (mCRMLookupModel m in SysInfo.mCRMLookUp.Where(x => x.wType.Equals("HABIT_OPTION")))
                __lst.Add(new Option { Key = m.wCode, Title = m.wTitle});
            //__lstAll.Add(new Option() { Title = "", Key = "0" });
            //__lstAll.AddRange(__lst);

            //__lst.Add(new Option { Title = "Like", Key = "L" });
            //__lst.Add(new Option { Title = "DisLike", Key = "D" });
            //__lst.Add(new Option { Title = "Sensitive", Key = "S" });

            //__lst.Add(new Option { Title = "喜歡", Key = "1" });
            //__lst.Add(new Option { Title = "不喜歡", Key = "2" });
            //__lst.Add(new Option { Title = "敏感", Key = "3" });

            __lstAll = __lst;
            __lstAll.Insert(0, new Option { Title = string.Empty, Key = " " });
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> OptionsAll { get { return __lstAll; } }
    }



}