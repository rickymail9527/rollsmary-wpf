using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class ChipRtnMTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lst_DICJ = new List<Option>();

        static ChipRtnMTypeLst() {
            __lst_DICJ.Add(new Option() { Key = "IOU", Title = Lang.typeChipRtnType_IOU });

            __lst.Add(new Option() { Key = "IOU", Title = Lang.typeChipRtnType_IOU });
            __lst.Add(new Option() { Key = "CH", Title = Lang.typeChipRtnType_CH });
            __lst.Add(new Option() { Key = "Y", Title = Lang.typeChipRtnType_Y });
            __lst.Add(new Option() { Key = "F", Title = Lang.typeChipRtnType_F });
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> Options_DICJ { get { return __lst_DICJ; } }
    }
}