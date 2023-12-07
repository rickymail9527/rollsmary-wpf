using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst.Financial {

    public class DiscountChipSourceTypeLst {

        private static List<Option> __lst = new List<Option>();

        static DiscountChipSourceTypeLst() {
            __lst.Add(new Option() {
                Key = "CHIPB",
                Title = Lang.typeChipTran_CHIPB,
                Icon = @"/RollsMary.Share;Component/Resources/images/icoChipB.png",
                Color = new SolidColorBrush(Color.FromArgb(255, 0, 45, 209)),
                ColorEnd = new SolidColorBrush(Color.FromArgb(255, 0, 42, 196))
            });

            __lst.Add(new Option() {
                Key = "CASH",
                Title = Lang.txtCash,
                Icon = @"/RollsMary.Share;Component/Resources/images/icoMoney.png",
                Color = new SolidColorBrush(Color.FromArgb(255, 153, 153, 0)),
                ColorEnd = new SolidColorBrush(Color.FromArgb(255, 153, 153, 0))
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