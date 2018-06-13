using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst {

    public class ChipTranTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static ChipTranTypeLst() {
            __lst.Add(new Option() { Key = "CR", Title = Lang.typeChipTran_CR , Color = new SolidColorBrush(Colors.Red) });
            __lst.Add(new Option() { Key = "CS", Title = Lang.typeChipTran_CS, Color = new SolidColorBrush(Colors.Green) });

            __lstAll.Add(new Option() { Key = string.Empty, Title = Lang.global_txtAll });
            __lstAll.AddRange(__lst);
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }
    }
}