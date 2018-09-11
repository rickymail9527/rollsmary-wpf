using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CiscoActionStatusLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();
        private static List<Option> __lstIVR = new List<Option>();

        static CiscoActionStatusLst() {
            __lst.Add(new Option() { Key = "CALLER_DISPLAY", Title = Lang.txtTelIn });
            __lst.Add(new Option() { Key = "CLICK_TO_DIAL", Title = Lang.txtTelOut });
            __lstAll.Add(new Option() { Key = string.Empty, Title = Lang.global_txtAll });
            __lstAll.AddRange(__lst);
            __lstIVR.AddRange(__lst);
            __lstIVR.Add(new Option() { Key = "I", Title = Lang.IVRStatus_I });
            __lstIVR.Add(new Option() { Key = "S", Title = Lang.IVRStatus_S });
            __lstIVR.Add(new Option() { Key = "T", Title = Lang.IVRStatus_T });
            __lstIVR.Add(new Option() { Key = "W", Title = Lang.IVRStatus_W });
            __lstIVR.Add(new Option() { Key = "F", Title = Lang.IVRStatus_F });
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }

        public static List<Option> OptionsIVR { get { return __lstIVR; } }
    }
}