using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CheckBoxValLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lst_KeyTrue = new List<Option>();
        private static List<Option> __lst_ATrue = new List<Option>();
        private static List<Option> __lst_OTrue = new List<Option>();
        private static List<Option> __lst_TTrue = new List<Option>();
        private static List<Option> __lst_OneTrue = new List<Option>();

        static CheckBoxValLst() {
            __lst.Add(new Option() { Key = Global.Constants.ConstantString.CHECKBOXVALUE_Y, Title = bool.TrueString });
            __lst.Add(new Option() { Key = Global.Constants.ConstantString.CHECKBOXVALUE_N, Title = bool.FalseString });

            __lst_ATrue.Add(new Option() { Key = "A", Title = bool.TrueString });
            __lst_ATrue.Add(new Option() { Key = "T", Title = bool.FalseString });

            __lst_TTrue.Add(new Option() { Key = "T", Title = bool.TrueString });
            __lst_TTrue.Add(new Option() { Key = "A", Title = bool.FalseString });

            __lst_OneTrue.Add(new Option() { Key = "1", Title = bool.TrueString });
            __lst_OneTrue.Add(new Option() { Key = "0", Title = bool.FalseString });

            __lst_KeyTrue.Add(new Option() { Key = "KEY", Title = bool.TrueString });
            __lst_KeyTrue.Add(new Option() { Key = "NORM", Title = bool.FalseString });

            __lst_OTrue.Add(new Option() { Key = "O", Title = bool.TrueString });
            __lst_OTrue.Add(new Option() { Key = "C", Title = bool.FalseString });
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> Options_ATrue { get { return __lst_ATrue; } }
        public static List<Option> Options_TTrue { get { return __lst_TTrue; } }

        public static List<Option> Options_OneTrue { get { return __lst_OneTrue; } }

        public static List<Option> Options_KeyTrue { get { return __lst_KeyTrue; } }

        public static List<Option> Options_OTrue { get { return __lst_OTrue; } }
    }
}