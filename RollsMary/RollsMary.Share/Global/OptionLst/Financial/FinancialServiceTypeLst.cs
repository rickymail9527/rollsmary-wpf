using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;



namespace RollsMary.Share.Global.OptionLst.Financial {

    public class FinancialServiceTypeLst {

        private static List<Option> __lst = new List<Option>();

        static FinancialServiceTypeLst() {
            __lst.Add(new Option() {
                Key = "WITHDRAWAL",
                Title = Lang.typeChipService_WITHDRAWAL,
                Icon = @"/RollsMary.Share;Component/Resources/images/icoWithdraw.png",
                Color = new SolidColorBrush(Color.FromArgb(255, 250, 20, 0)),
                ColorEnd = new SolidColorBrush(Color.FromArgb(255, 220, 20, 0))

            });


            __lst.Add(new Option() {
                Key = "TRANSFER",
                Title = Lang.typeChipService_TRANSFER,
                Icon = @"/RollsMary.Share;Component/Resources/images/icoTransfer.png",
                Color = new SolidColorBrush(Color.FromArgb(255, 225, 200, 0)),
                ColorEnd = new SolidColorBrush(Color.FromArgb(255, 225, 180, 0))
            });

            __lst.Add(new Option() {
                Key = "DEPOSIT",
                Title = Lang.typeChipService_DEPOSIT,
                Icon = @"/RollsMary.Share;Component/Resources/images/icoDeposit.png",
                Color = new SolidColorBrush(Color.FromArgb(255, 0, 45, 209)),
                ColorEnd = new SolidColorBrush(Color.FromArgb(255, 0, 42, 196))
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