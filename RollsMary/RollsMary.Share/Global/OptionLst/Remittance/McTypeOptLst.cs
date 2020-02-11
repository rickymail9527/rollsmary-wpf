using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;


namespace RollsMary.Share.Global.OptionLst.Remittance {
    public class McTypeOptLst {

        private static List<Option> __lst = new List<Option>();
        static McTypeOptLst() {

            __lst.Add(new Option() { Key = "A", Title = Lang.txtRemittanceMcType_A });
            __lst.Add(new Option() { Key = "M", Title = Lang.txtRemittanceMcType_M });
            __lst.Add(new Option() { Key = "P", Title = Lang.txtRemittanceMcType_P });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}
