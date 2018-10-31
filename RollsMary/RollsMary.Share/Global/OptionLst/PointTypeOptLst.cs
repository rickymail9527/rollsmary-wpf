using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class PointTypeOptLst {
        private static List<Option> __lst = new List<Option>();

        static PointTypeOptLst() {
            __lst.Add(new Option() { Key = "", Title = "-" });
            __lst.Add(new Option() { Key = "SHARE", Title = Lang.txtShareExpOnly });
            __lst.Add(new Option() { Key = "NOSHARE", Title = Lang.txtNonShareExpOnly });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
