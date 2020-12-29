using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TripAuthIdentityLst {
        private static List<Option> __lst = new List<Option>();

        static TripAuthIdentityLst() {
            __lst.Add(new Option() { Key = "", Title = Lang.txtTripAuthIdentity_None });
            __lst.Add(new Option() { Key = "AUTH", Title = Lang.global_btnNewAuthorize });
            __lst.Add(new Option() { Key = "AGENT", Title = Lang.global_AuthIdentityOWNER });
            __lst.Add(new Option() { Key = "BOSS", Title = Lang.global_AuthIdentityBOSS });
            __lst.Add(new Option() { Key = "MDBOSS", Title = Lang.txtMDBoss });
            __lst.Add(new Option() { Key = "CLIENT", Title = Lang.AuthIdentityCLIENT });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}