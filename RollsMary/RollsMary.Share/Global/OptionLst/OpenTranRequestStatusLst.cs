using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class OpenTranRequestStatusLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static OpenTranRequestStatusLst() {
            __lst.Add(new Option() { Key = "P", Title = Lang.txtOTRStatus_P });
            __lst.Add(new Option() { Key = "O", Title = Lang.txtOTRStatus_O });
            __lst.Add(new Option() { Key = "C", Title = Lang.txtOTRStatus_C });
            __lst.Add(new Option() { Key = "R", Title = Lang.txtOTRStatus_R });

            __lstAll.Add(new Option() { Key = "", Title = Lang.txtAll });
            __lstAll.AddRange(__lst);
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll {
            get {
                return __lstAll;
            }
        }
    }
}
