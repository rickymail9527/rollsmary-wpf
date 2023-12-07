using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class IDTypeOptionLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static IDTypeOptionLst() {
            //PASSPORT 護照, PERMIT 通行證, MOID 澳門居民身份証 ,HKID 香港居民身份証, CNID 中國居民身份証
            __lst.Add(new Option() { Key = "", Title = "" });
            __lst.Add(new Option() { Key = "ID", Title = Lang.wIDType_ID });
            __lst.Add(new Option() { Key = "PASSPORT", Title = Lang.wIDType_Passport });
            __lst.Add(new Option() { Key = "PERMIT", Title = Lang.wIDType_PERMIT });
            __lst.Add(new Option() { Key = "HKID", Title = Lang.wIDType_HKID });
            __lst.Add(new Option() { Key = "MOID", Title = Lang.wIDType_MOID });
            __lst.Add(new Option() { Key = "CNID", Title = Lang.wIDType_CNID });
            __lst.Add(new Option() { Key = "OTHERS", Title = Lang.txtOther });

        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll {
            get {
                if (__lst.Count > 0 && __lstAll.Count == 0) {
                    __lstAll.AddRange(__lst);
                    __lstAll.Insert(0, new Option() { Key = "", Title = Lang.txtAll });
                }
                return __lstAll;
            }
        }
    }
}