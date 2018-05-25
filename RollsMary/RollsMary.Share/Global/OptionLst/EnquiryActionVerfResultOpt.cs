using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class EnquiryActionVerfResultOpt {
        private static List<Option> __lst = new List<Option>();
        static EnquiryActionVerfResultOpt() {
            __lst.Add(new Option() { Key = "", Title = "" });
            __lst.Add(new Option() { Key = "Y", Title = Lang.global_txtSuccess });
            __lst.Add(new Option() { Key = "N", Title = Lang.type_ccAppStatus_FAIL });


        }

        public static List<Option> Options { get { return __lst; } }


    }
}
