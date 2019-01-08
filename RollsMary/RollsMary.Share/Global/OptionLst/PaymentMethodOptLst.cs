using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class PaymentMethodOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static PaymentMethodOptLst() {

            if (SysInfo.PaymentMethodList.Count > 0 && __lst.Count == 0) {
                foreach (var item in SysInfo.PaymentMethodList) {
                    __lst.Add(new Option() { Title = item.wTitle, Key = item.wCode });
                }
            }

            if (__lst.Count > 0 && __lstAll.Count == 0) {
                __lstAll.Add(new Option() { Key = "", Title = Lang.txtAll });
                __lstAll.AddRange(__lst);
            }

          

        }


        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }

    }
}