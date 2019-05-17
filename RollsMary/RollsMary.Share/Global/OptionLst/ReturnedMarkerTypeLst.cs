using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class ReturnedMarkerTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static ReturnedMarkerTypeLst() {
            __lst.Add(new Option() { Key = "Y", Title = Lang.global_optMarker_M });
            __lst.Add(new Option() { Key = "N", Title = Lang.txtNonExpiredMarker });
            __lst.Add(new Option() { Key = "I", Title = Lang.txtOnlyInterest_Opt });
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll {
            get {
                if (__lst.Count > 0 && __lstAll.Count == 0) {
                    __lstAll.AddRange(__lst);
                    __lstAll.Add(new Option() { Key = "", Title = Lang.txtAll });
                }
                return __lstAll;
            }
        }
    }
}