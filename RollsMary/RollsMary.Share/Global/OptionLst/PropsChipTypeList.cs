using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class PropsChipTypeList {

        private static List<Option> __lst = new List<Option>();

        static PropsChipTypeList() {

            __lst.Insert(0, new Option() { Key = "PLACE_CHIP", Title = Lang.txtPLACE_CHIP });
            //__lst.Insert(1, new Option() { Key = "TELEBET_CHIP", Title = Lang.txtTELEBET_CHIP });
        }

        public static List<Option> Options { get { return __lst; } }
    }

}



