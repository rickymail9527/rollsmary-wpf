using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CustomerGroupOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static CustomerGroupOptLst() {
            __lst.Add(new Option() { Key = "Normal", Title = Lang.global_txtCustomerGroup_Normal });
            __lst.Add(new Option() { Key = "OP", Title = Lang.global_txtCustomerGroup_OP });
            __lst.Add(new Option() { Key = "ST", Title = Lang.global_txtCustomerGroup_ST });
            __lst.Add(new Option() { Key = "ROVE", Title = Lang.global_txtCustomerGroup_ROVE });

            if (__lstAll.Count == 0 && Options != null && Options.Count > 0) {
                __lstAll.Add(new Option() { Key = String.Empty, Title = Lang.global_txtAll });
                __lstAll.AddRange(__lst);
            }
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }
    }
}