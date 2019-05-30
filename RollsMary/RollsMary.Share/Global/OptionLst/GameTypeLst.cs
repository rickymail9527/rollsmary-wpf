using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {

    public class GameTypeLst {
        private static List<Option> __lstAll = new List<Option>();

        static GameTypeLst() {
            __lstAll = SysInfo.mLookup.Where(x=>x.wType.Equals("GAMETYPE")).OrderBy(x => x.wSeqNo).Select(x => new Option() { Title = x.wTitle, Key = x.wSeqNo.ToString() }).ToList();
        }
        
        public static List<Option> OptionsAll {
            get {
                return __lstAll;
            }
        }
    }
}