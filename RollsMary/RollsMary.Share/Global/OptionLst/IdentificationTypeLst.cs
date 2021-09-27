using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class IdentificationTypeLst {
        private static List<Option> __lst = new List<Option>();

        static IdentificationTypeLst() {
            //PASSPORT 護照, PERMIT 通行證, MOID 澳門居民身份証 ,HKID 香港居民身份証, CNID 中國居民身份証
            __lst.Add(new Option() { Key = "1", Title = Lang.wIDType_MOID });
            __lst.Add(new Option() { Key = "2", Title = Lang.wIDType_HKID });
            __lst.Add(new Option() { Key = "3", Title = Lang.wIDType_CNID });
            __lst.Add(new Option() { Key = "4", Title = Lang.wIDType_Passport });
            __lst.Add(new Option() { Key = "5", Title = Lang.wIDType_PERMIT });
            __lst.Add(new Option() { Key = "6", Title = Lang.wIDType_OtherID });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}