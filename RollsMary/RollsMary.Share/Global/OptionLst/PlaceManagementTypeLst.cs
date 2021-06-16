using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class PlaceManagementTypeLst {
        private static List<Option> __list = new List<Option>();
        private static List<Option> __listAll = new List<Option>();

        static PlaceManagementTypeLst() {
            //__list.Add(new Option() { Key = "A", Title = Lang.global_txtGambleTable });
            __list.Add(new Option() { Key = "B", Title = Lang.wCurrCode });
            __list.Add(new Option() { Key = "C", Title = Lang.wItemName });
            __list.Add(new Option() { Key = "D", Title = Lang.txtBet });
        }

        public static List<Option> Options {
            get { return __list; }
        }

        public static List<Option> OptionsAll {
            get {
                if (__list.Count > 0 && __listAll.Count == 0) {
                    __listAll.Add(new Option() { Key = "", Title = Lang.txtAll });
                    __listAll.AddRange(__list);

                }
                return __listAll;
            }
        }
    }
}
