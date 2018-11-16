using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CustChipActionTypeLst {

        private static List<Option> __lst = new List<Option>();

        static CustChipActionTypeLst() {
            __lst.Add(new Option() {
                Key = "WITHDRAWAL",
                Title = Lang.typeChipService_WITHDRAWAL,
                Icon = @"/RollsMary.Share;Component/Resources/images/icoWithdraw.png",
            });

            __lst.Add(new Option() {
                Key = "DEPOSIT",
                Title = Lang.typeChipService_DEPOSIT,
                Icon = @"/RollsMary.Share;Component/Resources/images/icoDeposit.png",
            });
        }

        public static List<Option> Options {
            get {
                foreach (var item in __lst) {
                    item.IsEnabled = true;
                }
                return __lst;
            }
        }

    }
}