using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst {

    public class IOUTranTypeLst {
        private static List<Option> __lst_IOU = new List<Option>();
        private static List<Option> __lst_IOU_O = new List<Option>();
        private static List<Option> __lst_IOU_R = new List<Option>();

        private static List<Option> __lst_ALL = new List<Option>();
        private static List<Option> __lst_SPIOU_O = new List<Option>();
        private static List<Option> __lst_SPIOU_R = new List<Option>();

        private static List<Option> __lst_SPIOU_F = new List<Option>();
        private static List<Option> __lst_SPIOU_Y = new List<Option>();

        static IOUTranTypeLst() {
            __lst_IOU_O.Add(new Option() { Key = "IO", Title = Lang.type_IO, Color = new SolidColorBrush(Colors.Red) });
            __lst_IOU_O.Add(new Option() { Key = "SO", Title = Lang.type_SO, Color = new SolidColorBrush(Colors.Red) });
            __lst_IOU_O.Add(new Option() { Key = "CIO", Title = Lang.type_CIO, Color = new SolidColorBrush(Colors.Red) });
            __lst_IOU_O.Add(new Option() { Key = "PO", Title = Lang.type_PO, Color = new SolidColorBrush(Colors.Red) });

            __lst_SPIOU_F.Add(new Option() { Key = "IO", Title = Lang.type_IO, Color = new SolidColorBrush(Colors.Red) });
            __lst_SPIOU_F.Add(new Option() { Key = "SO", Title = Lang.type_SO, Color = new SolidColorBrush(Colors.Red) });
            __lst_SPIOU_F.Add(new Option() { Key = "CIO", Title = Lang.type_CIO, Color = new SolidColorBrush(Colors.Red) });
            __lst_SPIOU_F.Add(new Option() { Key = "TSO", Title = Lang.type_TSO, Color = new SolidColorBrush(Colors.Red) });

            __lst_IOU_R.Add(new Option() { Key = "IR", Title = Lang.type_IR, Color = new SolidColorBrush(Colors.Green) });
            __lst_IOU_R.Add(new Option() { Key = "SR", Title = Lang.type_SR, Color = new SolidColorBrush(Colors.Green) });
            __lst_IOU_R.Add(new Option() { Key = "CIR", Title = Lang.type_CIR, Color = new SolidColorBrush(Colors.Green) });
            __lst_IOU_R.Add(new Option() { Key = "PR", Title = Lang.type_PR, Color = new SolidColorBrush(Colors.Green) });

            __lst_SPIOU_O.Add(new Option() { Key = "TSO", Title = Lang.type_TSO, Color = new SolidColorBrush(Colors.Red) });
            __lst_SPIOU_O.Add(new Option() { Key = "CWO", Title = Lang.type_CWO, Color = new SolidColorBrush(Colors.Red) });

            __lst_SPIOU_R.Add(new Option() { Key = "TSR", Title = Lang.type_TSR, Color = new SolidColorBrush(Colors.Green) });
            __lst_SPIOU_R.Add(new Option() { Key = "CWR", Title = Lang.type_CWR, Color = new SolidColorBrush(Colors.Green) });

            __lst_IOU.AddRange(__lst_IOU_O);
            __lst_IOU.AddRange(__lst_IOU_R);

            __lst_SPIOU_Y.AddRange(__lst_IOU_O);
            __lst_SPIOU_Y.AddRange(__lst_SPIOU_O);

            __lst_ALL.AddRange(__lst_IOU);
            __lst_ALL.AddRange(__lst_SPIOU_O);
            __lst_ALL.AddRange(__lst_SPIOU_R);
        }

        public static List<Option> Options_IOU { get { return __lst_IOU; } }
        public static List<Option> Options_IOU_O { get { return __lst_IOU_O; } }
        public static List<Option> Options_lst_IOU_R { get { return __lst_IOU_R; } }
        public static List<Option> Options_All { get { return __lst_ALL; } }
        public static List<Option> Options_SPIOU_O { get { return __lst_SPIOU_O; } }
        public static List<Option> Options_SPIOU_R { get { return __lst_SPIOU_R; } }
        public static List<Option> Options_SPIOU_F { get { return __lst_SPIOU_F; } }
        public static List<Option> Options_SPIOU_Y { get { return __lst_SPIOU_Y; } }
    }
}