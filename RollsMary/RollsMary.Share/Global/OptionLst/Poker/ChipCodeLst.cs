using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class ChipCodeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();


        static ChipCodeLst() {


            __lst.Add(new Option() { Key = "POKER", Title = Lang.type_CounterChipCode_POKER });




            __lstAll.Add(new Option() { Key = "POKER", Title = Lang.type_CounterChipCode_POKER });
            __lstAll.Add(new Option() { Key = "", Title = Lang.txtAll });

        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }
    }
}