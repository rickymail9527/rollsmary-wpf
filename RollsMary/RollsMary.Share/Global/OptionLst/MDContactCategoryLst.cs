using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class MDContactCategoryLst {
        private static List<Option> __lst = new List<Option>();

        static MDContactCategoryLst() {


            __lst.Add(new Option() { Key = "MD_VISFATOR", Title = Lang.txtMD_VISFATOR });
            __lst.Add(new Option() { Key = "MD_TRANFOLLOW", Title = Lang.txtMD_TRANFOLLOW });
            __lst.Add(new Option() { Key = "MD_SERCOUNTER", Title = Lang.txtMD_SERCOUNTER });
            __lst.Add(new Option() { Key = "MD_IDENTITY", Title = Lang.txtMD_IDENTITY });
            __lst.Add(new Option() { Key = "MD_SWITCHEDCOMM", Title = Lang.txtMD_SWITCHEDCOMM });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}
