using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.BPlay {

    public class BPlayCapitalTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lst_Comm = new List<Option>();

        private static List<Option> __settleItemlst = new List<Option>();

        static BPlayCapitalTypeLst() {
            __lst.Add(new Option() { Key = "CC", Title = Lang.typeBPlayCapital_CHIP });
            __lst.Add(new Option() { Key = "C", Title = Lang.typeBPlayCapital_CASH });
            __lst.Add(new Option() { Key = "I", Title = Lang.typeBPlayCapital_IOU });
            __lst.Add(new Option() { Key = "CM", Title = Lang.typeBPlayCapital_MCASH });
            __lst.Add(new Option() { Key = "S", Title = Lang.typeBPlayCapital_CAPITAL });
            __lst.Add(new Option() { Key = "M", Title = Lang.typeBPlayCapital_MTH });

            __lst_Comm.Add(new Option() { Key = "CC", Title = Lang.typeBPlayCapital_CHIP });
            __lst_Comm.Add(new Option() { Key = "C", Title = Lang.typeBPlayCapital_CASH });
            __lst_Comm.Add(new Option() { Key = "I", Title = Lang.typeBPlayCapital_IOU });
            __lst_Comm.Add(new Option() { Key = "CM", Title = Lang.typeBPlayCapital_MCASH });
            __lst_Comm.Add(new Option() { Key = "S", Title = Lang.typeBPlayCapital_CAPITAL });
            __lst_Comm.Add(new Option() { Key = "M", Title = Lang.typeBPlayCapital_MTH });


            __settleItemlst.Add(new Option() { Key = "S", Title = Lang.typeBPlayCapital_CAPITAL });
            __settleItemlst.Add(new Option() { Key = "M", Title = Lang.typeBPlayCapital_MTH });
        }



        public static List<Option> Options { get { return __lst; } }
        public static List<Option> Options_Comm { get { return __lst_Comm; } }

        public static List<Option> SettleItemOptions { get { return __settleItemlst; } }
    }
}
