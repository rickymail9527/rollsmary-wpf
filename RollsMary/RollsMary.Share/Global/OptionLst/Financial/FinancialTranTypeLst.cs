using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst.Financial {

    public class FinancialTranTypeLst {

        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lst_DICJ = new List<Option>();

        static FinancialTranTypeLst() {
            __lst.Add(new Option() {
                Key = "CHIPB",
                Title = Lang.typeChipTran_CHIPB,
                Icon = @"/RollsMary.Share;Component/Resources/images/icoChipB.png",
                Color = new SolidColorBrush(Color.FromArgb(255, 0, 45, 209)),
                ColorEnd = new SolidColorBrush(Color.FromArgb(255, 0, 42, 196))
            });

            __lst.Add(new Option() {
                Key = "CHIPI",
                Title = Lang.typeChipTran_CHIPI,
                Icon = @"/RollsMary.Share;Component/Resources/Images/icoChipI.png",
                Color = new SolidColorBrush(Color.FromArgb(255, 229, 20, 0)),
                ColorEnd = new SolidColorBrush(Color.FromArgb(255, 140, 20, 0))
            });

            __lst_DICJ.AddRange(__lst);

            __lst.Add(new Option() {
                Key = "MTHINTEREST",
                Title = Lang.typeChipTran_MTHINTEREST,
                Icon = @"/RollsMary.Share;Component/Resources/Images/icoMthInterest.png",
                Color = new SolidColorBrush(Color.FromArgb(255, 0, 150, 21)),
                ColorEnd = new SolidColorBrush(Color.FromArgb(255, 0, 140, 20))
            });

            __lst.Add(new Option() {
                Key = "CAPITAL",
                Title = Lang.typeChipTran_CAPITAL,
                Icon = @"/RollsMary.Share;Component/Resources/Images/icoCapital.png",
                Color = new SolidColorBrush(Color.FromArgb(255, 240, 159, 0)),
                ColorEnd = new SolidColorBrush(Color.FromArgb(255, 225, 148, 0))
            });

            __lst.Add(new Option() {
                Key = "FREEZE",
                Title = Lang.typeChipTran_FREEZE,
                Icon = @"/RollsMary.Share;Component/Resources/Images/icoFreezeM.png",
                Color = new SolidColorBrush(Color.FromArgb(255, 0, 149, 219)),
                ColorEnd = new SolidColorBrush(Color.FromArgb(255, 0, 139, 204))
            });

            __lst.Add(new Option() {
                Key = "HOLD",
                Title = Lang.typeChipTran_HOLD,
                Icon = @"/RollsMary.Share;Component/Resources/Images/icoHold.png",
                Color = new SolidColorBrush(Color.FromArgb(255, 110, 0, 0)),
                ColorEnd = new SolidColorBrush(Color.FromArgb(255, 103, 0, 0))
            });


            if (!SysInfo.IsTelB) {

                __lst.Add(new Option() {
                    Key = "IOUSTORE",
                    Title = Lang.global_txtIOUStore,
                    //Icon = @"/RollsMary.Share;Component/Resources/Images/icoHold.png",
                    Color = new SolidColorBrush(Color.FromArgb(237, 220, 64, 1)),
                    ColorEnd = new SolidColorBrush(Color.FromArgb(237, 210, 64, 1))
                });

                __lst.Add(new Option() {
                    Key = "GROUPM",
                    Title = Lang.global_txtGROUPM,
                    //Icon = @"/RollsMary.Share;Component/Resources/Images/icoHold.png",
                    Color = new SolidColorBrush(Color.FromArgb(255, 185, 66, 244)),
                    ColorEnd = new SolidColorBrush(Color.FromArgb(255, 185, 66, 244))
                });

            }
        }

        public static List<Option> Options {
            get {
                foreach (var item in __lst) {
                    item.IsEnabled = true;
                }
                return __lst;
            }
        }
        public static List<Option> Options_DICJ {
            get {
                foreach (var item in __lst_DICJ) {
                    item.IsEnabled = true;
                }
                return __lst_DICJ;
            }
        }


    }
}