using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
namespace RollsMary.Share.Global.OptionLst {
    public class ProductTypeLst {
        private static List<Option> __lst = new List<Option>();

        static ProductTypeLst() {

            __lst.Add(new Option() { Key = "A", Title = "A" });
            __lst.Add(new Option() { Key = "B", Title = "B" });
            __lst.Add(new Option() { Key = "Y", Title = Lang.txtOperating });
            //__lst.Add(new Option() { Key = "T", Title = Lang.txtTelbDetail });
        }




        public static List<Option> Options { get { return __lst; } }

    }
}
