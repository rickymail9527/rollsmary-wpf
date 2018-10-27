using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Financial {

    public class FinancialServiceTypeLst {

        private static List<Option> __lst = new List<Option>();

        static FinancialServiceTypeLst() {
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

            __lst.Add(new Option() {
                Key = "TRANSFER",
                Title = Lang.typeChipService_TRANSFER,
                Icon = @"/RollsMary.Share;Component/Resources/images/icoTransfer.png",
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