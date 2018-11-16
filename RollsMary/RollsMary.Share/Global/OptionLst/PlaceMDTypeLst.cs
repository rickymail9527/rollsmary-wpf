using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
namespace RollsMary.Share.Global.OptionLst {
    public class PlaceMDTypeLst {
        private static List<Option> __lst = new List<Option>();

        static PlaceMDTypeLst() {
            __lst.Add(new Option() { Key = "A", Title = Lang.txtStayContact });
            __lst.Add(new Option() { Key = "B", Title = Lang.txtFollowContact });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}
