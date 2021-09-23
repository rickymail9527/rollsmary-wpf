
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class ChipTranOnTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static ChipTranOnTypeLst() {
            //__lst.Add(new Option() { Key = "CR", Title = Lang.typeChipTran_CR , Color = new SolidColorBrush(Colors.Red) });
            //__lst.Add(new Option() { Key = "CS", Title = Lang.typeChipTran_CS, Color = new SolidColorBrush(Colors.Green) });

            __lstAll.Add(new Option() { Key = string.Empty, Title = Lang.global_txtAll });
            __lstAll.AddRange(__lst);
            __lst.Add(new Option() { Key = "ALL", Title = Lang.global_txtChipTranTypeB });
            __lst.Add(new Option() { Key = "TRANSFER", Title = Lang.typeChipService_TRANSFER });
            __lst.Add(new Option() { Key = "ATA", Title = Lang.typeChipService_ATA });
            __lst.Add(new Option() { Key = "BTA", Title = Lang.typeChipService_BTA });
            __lst.Add(new Option() { Key = "PROGRAM", Title = Lang.typeChipService_PROGRAM });
            __lst.Add(new Option() { Key = "MARKER", Title = Lang.typeChipService_MARKER });
            __lst.Add(new Option() { Key = "CRM", Title = Lang.txtDept_Room });

            __lstAll.Add(new Option() { Key = string.Empty, Title = Lang.global_txtAll });
            __lstAll.AddRange(__lst);
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }
    }
}
