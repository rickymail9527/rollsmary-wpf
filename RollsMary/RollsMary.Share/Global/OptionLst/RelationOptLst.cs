using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class RelationOptLst {
        private static List<Option> __lst = new List<Option>();
        static RelationOptLst() {

            __lst.Add(new Option() { Key = "P", Title = Lang.txtPARENT });
            __lst.Add(new Option() { Key = "S", Title = Lang.txtSpouse2 });
            __lst.Add(new Option() { Key = "B", Title = Lang.txtBrotherSister });
            __lst.Add(new Option() { Key = "R", Title = Lang.txtRelative });
            __lst.Add(new Option() { Key = "F", Title = Lang.txtFriend });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}
