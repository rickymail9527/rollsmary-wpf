using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class ExcelImportStatusOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static ExcelImportStatusOptLst() {
            __lst.Add(new Option() { Key = "Y", Title = Lang.txtValidImport });
            __lst.Add(new Option() { Key = "N", Title = Lang.txtNotValidImport });

            __lstAll.Add(new Option { Key = "", Title = Lang.All });
            foreach (Option opt in __lst)
                __lstAll.Add(opt);
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }
    }
}
