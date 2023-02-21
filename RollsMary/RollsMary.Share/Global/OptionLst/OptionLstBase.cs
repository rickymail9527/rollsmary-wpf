using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class OptionLstBase {
        private static List<Option> __lstAll = new List<Option>();

        public static List<Option> Options { get; set; }

        public static List<Option> OptionsAll {
            get {
                if (__lstAll.Count == 0 && Options != null && Options.Count > 0) {
                    __lstAll = Options;
                    __lstAll.Insert(0, new Option() { Key = String.Empty, Title = Lang.global_txtAll });
                }
                return __lstAll;
            }
        }
    }
}