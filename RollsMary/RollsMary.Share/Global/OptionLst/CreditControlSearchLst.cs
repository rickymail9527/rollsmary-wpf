using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CreditControlSearchLst {
        private static List<Option> __lst = new List<Option>();

        private static List<Option> __Typelst = new List<Option>();
        private static List<Option> __Identitylst = new List<Option>();

        static CreditControlSearchLst() {
            __lst.Add(new Option() { Key = "N", Title = Lang.global_txtStanda });
            __lst.Add(new Option() { Key = "Y", Title = Lang.txtShowSubLevel });
            __lst.Add(new Option() { Key = "D", Title = Lang.global_txtDirectLoan });
            __lst.Add(new Option() { Key = "A", Title = Lang.wAgent });
            __lst.Add(new Option() { Key = "S", Title = Lang.txtShareLine });

            __Typelst.Add(new Option() { Key = "N", Title = Lang.global_txtStanda });
            __Typelst.Add(new Option() { Key = "Y", Title = Lang.txtShowSubLevel });
            __Typelst.Add(new Option() { Key = "D", Title = Lang.global_txtDirectLoan });

            __Identitylst.Add(new Option() { Key = "A", Title = Lang.wAgent });
            __Identitylst.Add(new Option() { Key = "S", Title = Lang.txtShareLine });
            __Identitylst.Add(new Option() { Key = "L", Title = Lang.txtAll });
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> TypeOptions { get { return __Typelst; } }
        public static List<Option> IdentityOptions { get { return __Identitylst; } }
    }
}