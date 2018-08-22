using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class TelbWalletTranRatioOptLst {

        private static List<Option> __HKDLst = new List<Option>();
        private static List<Option> __HKDCRLst = new List<Option>();
        private static List<Option> __CNYLst = new List<Option>();
        private static List<Option> __CNYCRLst = new List<Option>();
        private static List<Option> __HKDLstAll = new List<Option>();
        private static List<Option> __CNYLstAll = new List<Option>();

        private static List<Option> __AllLst = new List<Option>();

        static TelbWalletTranRatioOptLst() {
            __HKDLst.Add(new Option() { Key = "0", Title = Lang.txtTelbBPlayRatio_0 });
            __HKDLst.Add(new Option() { Key = "50.0000", Title = "50%" });
            __HKDLst.Add(new Option() { Key = "80.0000", Title = "80%" });

            __HKDCRLst.Add(new Option() { Key = "0", Title = Lang.txtTelbBPlayRatio_0 });
            __HKDCRLst.Add(new Option() { Key = "50.0000", Title = "50%" });
            __HKDCRLst.Add(new Option() { Key = "80.0000", Title = "80%" });
            __HKDCRLst.Add(new Option() { Key = "86.0000", Title = "86%" });

            __HKDLstAll.Add(new Option() { Key = "-1", Title = Lang.txtAll });
            __HKDLstAll.AddRange(__HKDCRLst);

            __CNYLst.Add(new Option() { Key = "0", Title = Lang.txtTelbBPlayRatio_0 });
            __CNYLst.Add(new Option() { Key = "50.0000", Title = "50%" });
            __CNYLst.Add(new Option() { Key = "85.0000", Title = "85%" });

            __CNYCRLst.Add(new Option() { Key = "0", Title = Lang.txtTelbBPlayRatio_0 });
            __CNYCRLst.Add(new Option() { Key = "50.0000", Title = "50%" });
            __CNYCRLst.Add(new Option() { Key = "85.0000", Title = "85%" });
            __CNYCRLst.Add(new Option() { Key = "88.0000", Title = "88%" });

            __CNYLstAll.Add(new Option() { Key = "-1", Title = Lang.txtAll });
            __CNYLstAll.AddRange(__CNYCRLst);

            __AllLst.Add(new Option() { Key = "-1", Title = Lang.txtAll });
            __AllLst.Add(new Option() { Key = "0", Title = Lang.txtTelbBPlayRatio_0 });
            __AllLst.Add(new Option() { Key = "50.0000", Title = "50%" });
            __AllLst.Add(new Option() { Key = "80.0000", Title = "80%" });
            __AllLst.Add(new Option() { Key = "85.0000", Title = "85%" });
            __AllLst.Add(new Option() { Key = "86.0000", Title = "86%" });
            __AllLst.Add(new Option() { Key = "88.0000", Title = "88%" });


        }
        public static List<Option> OptionsHKD { get { return __HKDLst; } }
        public static List<Option> OptionsHKDCR { get { return __HKDCRLst; } }
        public static List<Option> OptionsCNY { get { return __CNYLst; } }
        public static List<Option> OptionsCNYCR { get { return __CNYCRLst; } }

        public static List<Option> OptionsHKDAll { get { return __HKDLstAll; } }
        public static List<Option> OptionsCNYAll { get { return __CNYLstAll; } }

        public static List<Option> OptionsAll { get { return __AllLst; } }


    }
}
