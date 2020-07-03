using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst {

    // This option lst for Transfer Centre return convert
    // Match in SP : spa.SetTransferCentre
    public class TranTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstBlackListLogTranType = new List<Option>();

        static TranTypeLst() {
            //Void & Update Display
            __lst.Add(new Option() { Key = "VOID", Title = Lang.global_btnCancel, Color = new SolidColorBrush(Colors.Red) });
            __lst.Add(new Option() { Key = "UPDATE", Title = Lang.global_btnEdit, Color = new SolidColorBrush(Colors.Green) });

            //Special for Cash display Type only
            __lst.Add(new Option() { Key = "CASHR", Title = Lang.type_CASHR, Color = new SolidColorBrush(Colors.Red) });
            __lst.Add(new Option() { Key = "CASHS", Title = Lang.type_CASHS, Color = new SolidColorBrush(Colors.Green) });

            __lst.Add(new Option() { Key = "CR", Title = Lang.type_CR, Color = new SolidColorBrush(Colors.Red) });
            __lst.Add(new Option() { Key = "CS", Title = Lang.type_CS, Color = new SolidColorBrush(Colors.Green) });

            // Special for Chip I display type only
            __lst.Add(new Option() { Key = "ICR", Title = Lang.type_ICR, Color = new SolidColorBrush(Colors.Red) });
            __lst.Add(new Option() { Key = "ICS", Title = Lang.type_ICS, Color = new SolidColorBrush(Colors.Green) });

            __lst.Add(new Option() { Key = "IO", Title = Lang.type_IO, Color = new SolidColorBrush(Colors.Red) });
            __lst.Add(new Option() { Key = "IR", Title = Lang.type_IR, Color = new SolidColorBrush(Colors.Green) });
            __lst.Add(new Option() { Key = "SO", Title = Lang.type_SO, Color = new SolidColorBrush(Colors.Red) });
            __lst.Add(new Option() { Key = "SR", Title = Lang.type_SR, Color = new SolidColorBrush(Colors.Green) });
            __lst.Add(new Option() { Key = "CIO", Title = Lang.type_CIO, Color = new SolidColorBrush(Colors.Red) });
            __lst.Add(new Option() { Key = "CIR", Title = Lang.type_CIR, Color = new SolidColorBrush(Colors.Green) });

            __lst.Add(new Option() { Key = "TSO", Title = Lang.type_TSO, Color = new SolidColorBrush(Colors.Red) });
            __lst.Add(new Option() { Key = "TSR", Title = Lang.type_TSR, Color = new SolidColorBrush(Colors.Green) });
            __lst.Add(new Option() { Key = "CWO", Title = Lang.type_CWO, Color = new SolidColorBrush(Colors.Red) });
            __lst.Add(new Option() { Key = "CWR", Title = Lang.type_CWR, Color = new SolidColorBrush(Colors.Green) });

            // Special for Capital display type only
            __lst.Add(new Option() { Key = "MCR", Title = Lang.type_MCR, Color = new SolidColorBrush(Colors.Red) });
            __lst.Add(new Option() { Key = "MCS", Title = Lang.type_MCS, Color = new SolidColorBrush(Colors.Green) });

            __lst.Add(new Option() { Key = "HCR", Title = Lang.type_HCR, Color = new SolidColorBrush(Colors.Red) });
            __lst.Add(new Option() { Key = "HCS", Title = Lang.type_HCS, Color = new SolidColorBrush(Colors.Green) });

            __lst.Add(new Option() { Key = "FCR", Title = Lang.type_CR, Color = new SolidColorBrush(Colors.Red) });
            __lst.Add(new Option() { Key = "FCS", Title = Lang.type_CS, Color = new SolidColorBrush(Colors.Green) });

            __lst.Add(new Option() { Key = "FFCR", Title = Lang.type_CR, Color = new SolidColorBrush(Colors.Red) });
            __lst.Add(new Option() { Key = "FFCS", Title = Lang.type_CS, Color = new SolidColorBrush(Colors.Green) });

            __lst.Add(new Option() { Key = "FYCR", Title = Lang.type_CR, Color = new SolidColorBrush(Colors.Red) });
            __lst.Add(new Option() { Key = "FYCS", Title = Lang.type_CS, Color = new SolidColorBrush(Colors.Green) });

            __lst.Add(new Option() { Key = "SCR", Title = Lang.type_CR, Color = new SolidColorBrush(Colors.Red) });
            __lst.Add(new Option() { Key = "SCS", Title = Lang.type_CS, Color = new SolidColorBrush(Colors.Green) });

            __lst.Add(new Option() { Key = "CCR", Title = Lang.type_CR, Color = new SolidColorBrush(Colors.Red) });
            __lst.Add(new Option() { Key = "CCS", Title = Lang.type_CS, Color = new SolidColorBrush(Colors.Green) });

            __lst.Add(new Option() { Key = "YCR", Title = Lang.type_CR, Color = new SolidColorBrush(Colors.Red) });
            __lst.Add(new Option() { Key = "YCS", Title = Lang.type_CS, Color = new SolidColorBrush(Colors.Green) });

            __lst.Add(new Option() { Key = "OCR", Title = Lang.type_CR, Color = new SolidColorBrush(Colors.Red) });
            __lst.Add(new Option() { Key = "OCS", Title = Lang.type_CS, Color = new SolidColorBrush(Colors.Green) });

            __lst.Add(new Option() { Key = "GCR", Title = Lang.type_CR, Color = new SolidColorBrush(Colors.Red) });
            __lst.Add(new Option() { Key = "GCS", Title = Lang.type_CS, Color = new SolidColorBrush(Colors.Green) });

            __lst.Add(new Option() { Key = "PO", Title = Lang.type_PO, Color = new SolidColorBrush(Colors.Red) });
            __lst.Add(new Option() { Key = "PR", Title = Lang.type_PR, Color = new SolidColorBrush(Colors.Green) });

            //For黑名單報表  OP#33185, OP#26107 黑名單報表加上CheckIN的LogTranType
            __lstBlackListLogTranType.AddRange(__lst);
            __lstBlackListLogTranType.Add(new Option() { Key = "CHECKIN", Title = Lang.txtCheckIn, Color = new SolidColorBrush(Colors.Red) }); ;
        }

        public static List<Option> Options { get { return __lst; } }

        /// <summary>
        ///  OP#33185, OP#26107 黑名單報表加上CheckIN的LogTranType
        /// </summary>
        public static List<Option> Options_BlackListLogTranType { get { return __lstBlackListLogTranType; } }
    }
}