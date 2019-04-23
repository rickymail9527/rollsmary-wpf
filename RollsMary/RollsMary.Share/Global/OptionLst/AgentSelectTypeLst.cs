using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentSelectTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static AgentSelectTypeLst() {
            __lst.Add(new Option() { Key = "N", Title = Lang.global_txtStanda });
            __lst.Add(new Option() { Key = "Y", Title = Lang.txtShareWithDownLine });
            __lst.Add(new Option() { Key = "D", Title = Lang.txtDirectCreditAccWithDownLine });
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }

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