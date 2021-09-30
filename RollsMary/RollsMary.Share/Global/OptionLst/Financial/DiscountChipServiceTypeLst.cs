using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;



namespace RollsMary.Share.Global.OptionLst.Financial {

    public class DiscountChipServiceTypeLst {

        private static List<Option> __lst = new List<Option>();

        static DiscountChipServiceTypeLst() {
            __lst.Add(new Option() {
                Key = "BUY",
                Title = Lang.txtDiscountChip_BUY,
                //Icon = @"/RollsMary.Share;Component/Resources/images/icoWithdraw.png",
                Color = new SolidColorBrush(Color.FromArgb(255, 204, 0, 102)),
                ColorEnd = new SolidColorBrush(Color.FromArgb(255, 204, 0, 102))
            });

            __lst.Add(new Option() {
                Key = "SELL",
                Title = Lang.txtDiscountChip_SELL,
                //Icon = @"/RollsMary.Share;Component/Resources/images/icoDeposit.png",
                Color = new SolidColorBrush(Color.FromArgb(255, 0, 204, 0)),
                ColorEnd = new SolidColorBrush(Color.FromArgb(255, 0, 204, 0))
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