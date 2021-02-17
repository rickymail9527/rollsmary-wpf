using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class ChipTypeLst {

        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        //Special for CreditControl
        private static List<Option> __lstComm = new List<Option>();

        static ChipTypeLst() {
            __lst.Add(new Option() { Key = "B", Title = Lang.global_txtChipTranTypeB });
            __lst.Add(new Option() { Key = "I", Title = Lang.global_txtChipTranTypeI });

            __lstComm.AddRange(__lst);
            __lstComm.Add(new Option() { Key = "C", Title = Lang.txtOutstandingCommission });

            __lst.Add(new Option() { Key = "CASH", Title = Lang.txtCash });

            __lstAll.Add(new Option() { Key = string.Empty, Title = Lang.global_txtAll });
            __lstAll.AddRange(__lst);
        }

        public static List<Option> Options {
            get {
                foreach (var item in __lst) {
                    item.IsEnabled = true;
                }
                return __lst;
            }
        }

        public static List<Option> OptionsAll {
            get {
                foreach (var item in __lstAll) {
                    item.IsEnabled = true;
                }
                return __lstAll;
            }
        }

        public static List<Option> Options_Comm {
            get {
                foreach (var item in __lstComm) {
                    item.IsEnabled = true;
                }
                return __lstComm;
            }
        }
    }
}