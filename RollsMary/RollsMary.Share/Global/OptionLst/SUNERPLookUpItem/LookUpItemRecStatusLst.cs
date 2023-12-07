using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.SUNERPLookUpItem {

    public class LookUpItemRecStatusLst {
        private static List<Option> __lstAll = new List<Option>();
        private static List<Option> __lst = new List<Option>();

        static LookUpItemRecStatusLst() {
            __lstAll.Add(new Option() { Key = "A", Title = Lang.typeStatus_ACTIVE });
            __lstAll.Add(new Option() { Key = "T", Title = Lang.statusInactive });

            __lst.Add(new Option() { Key = "", Title = Lang.txtPleaseChoose });
            __lst.AddRange(__lstAll);
            __lstAll.Insert(0, new Option() { Key = "", Title = Lang.txtAll });

        }

        public static List<Option> OptionsAll { get { return __lstAll; } }
        public static List<Option> Options { get { return __lst; } }
    }
}