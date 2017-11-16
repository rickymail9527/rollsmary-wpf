using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class CommentStatusLst {
        private static List<Option> __lst = new List<Option>();

        static CommentStatusLst() {
            __lst.Add(new Option() { Key = "PENDING", Title = Lang.IOUBonusStatusP, wDescr = "#e6b856" });
            __lst.Add(new Option() { Key = "SETTLED", Title = Lang.txtHandled, wDescr = "#55b85d" });
            __lst.Add(new Option() { Key = "CANCELED", Title = Lang.txtStatusCancel, wDescr = "#f2b5b5" });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
