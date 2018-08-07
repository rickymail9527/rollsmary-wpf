using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Share.Global.OptionLst {

    public class RollTranInTouchStatusLst {
        private static List<Option> __lst = new List<Option>();

        private static List<Option> __clstAll = new List<Option>();

        static RollTranInTouchStatusLst() {
            __lst.Add(new Option() { Key = "N", Title = Lang.txtNOT_TOUCHED });
            __lst.Add(new Option() { Key = "T", Title = Lang.txtTOUCHED });
            __lst.Add(new Option() { Key = "D", Title = Lang.txtDONTDISTURB });
            __lst.Add(new Option() { Key = "L", Title = Lang.txtLeft });


            __clstAll.Add(new Option() { Key = "", Title = Lang.txtAll });
            __clstAll.AddRange(__lst);
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> OptionsAll { get { return __clstAll; } }
    }
}