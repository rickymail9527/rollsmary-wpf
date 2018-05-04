using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class IVRTelStatusOptLst {
        private static List<Option> __lst = new List<Option>();

        static IVRTelStatusOptLst() {
            //PASSPORT 護照, PERMIT 通行證, MOID 澳門居民身份証 ,HKID 香港居民身份証, CNID 中國居民身份証
            __lst.Add(new Option() { Key = "A", Title = Lang.wActivated });
            __lst.Add(new Option() { Key = "I", Title = Lang.wNotActivated });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}
