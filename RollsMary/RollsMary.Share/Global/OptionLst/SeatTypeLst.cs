using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Share.Global.OptionLst {

    public class SeatTypeLst {
        private static List<Option> __lst = new List<Option>();

        private static List<Option> __clstAll = new List<Option>();

        static SeatTypeLst() {
            __lst.Add(new Option() { Key = "SIT", Title = Lang.txtSit });
            __lst.Add(new Option() { Key = "STAND", Title = Lang.txtStand });

            __clstAll.Add(new Option() { Key = "", Title = Lang.txtAll });
            __clstAll.AddRange(__lst);
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> OptionsAll { get { return __clstAll; } }
    }
}