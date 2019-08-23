using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class TelbWalletTranRatioOptLst {

        //-------------------------------------------------------
        //HKD
        private static List<Option> __HKDLst = new List<Option>();
        private static List<Option> __HKDCRLst = new List<Option>();
        private static List<Option> __HKDLst_OITLine = new List<Option>();

        public static List<Option> OptionsHKD { get { return __HKDLst; } }
        public static List<Option> OptionsHKDCR { get { return __HKDCRLst; } }
        public static List<Option> OptionsHKD_OITLine { get { return __HKDLst_OITLine; } }
        //-------------------------------------------------------
        //CNY
        private static List<Option> __CNYLst = new List<Option>();
        private static List<Option> __CNYCRLst = new List<Option>();
        private static List<Option> __CNYLst_OITLine = new List<Option>();

        public static List<Option> OptionsCNY { get { return __CNYLst; } }
        public static List<Option> OptionsCNYCR { get { return __CNYCRLst; } }
        public static List<Option> OptionsCNY_OITLine { get { return __CNYLst_OITLine; } }
        //-------------------------------------------------------
        //all ratio list for filter list[好E投錢包管理V3]
        private static List<Option> __HKDLstAll = new List<Option>();
        private static List<Option> __CNYLstAll = new List<Option>();
        private static List<Option> __AllLst = new List<Option>();

        public static List<Option> OptionsHKDAll { get { return __HKDLstAll; } }
        public static List<Option> OptionsCNYAll { get { return __CNYLstAll; } }
        public static List<Option> OptionsAll { get { return __AllLst; } }


        static TelbWalletTranRatioOptLst() {
            //-------------------------------------------------------
            //HKD
            //deposit list
            __HKDLst.Add(new Option() { Key = "0", Title = Lang.txtTelbBPlayRatio_0 });
            __HKDLst.Add(new Option() { Key = "50.0000", Title = "50%" });
            __HKDLst.Add(new Option() { Key = "80.0000", Title = "80%" });

            //withdrawal list
            __HKDCRLst.Add(new Option() { Key = "0", Title = Lang.txtTelbBPlayRatio_0 });
            __HKDCRLst.Add(new Option() { Key = "50.0000", Title = "50%" });
            __HKDCRLst.Add(new Option() { Key = "80.0000", Title = "80%" });
            __HKDCRLst.Add(new Option() { Key = "86.0000", Title = "86%" });

            //OIT Line[deposit][withdrawal]
            __HKDLst_OITLine.Add(new Option() { Key = "0", Title = Lang.txtTelbBPlayRatio_0 });
            __HKDLst_OITLine.Add(new Option() { Key = "50.0000", Title = "50%" });
            __HKDLst_OITLine.Add(new Option() { Key = "83.0000", Title = "83%" });

            //-------------------------------------------------------
            //CNY
            //deposit list
            __CNYLst.Add(new Option() { Key = "0", Title = Lang.txtTelbBPlayRatio_0 });
            __CNYLst.Add(new Option() { Key = "50.0000", Title = "50%" });
            __CNYLst.Add(new Option() { Key = "85.0000", Title = "85%" });

            //withdrawal list
            __CNYCRLst.Add(new Option() { Key = "0", Title = Lang.txtTelbBPlayRatio_0 });
            __CNYCRLst.Add(new Option() { Key = "50.0000", Title = "50%" });
            __CNYCRLst.Add(new Option() { Key = "85.0000", Title = "85%" });
            __CNYCRLst.Add(new Option() { Key = "88.0000", Title = "88%" });

            //OIT Line[deposit][withdrawal]
            __CNYLst_OITLine.Add(new Option() { Key = "0", Title = Lang.txtTelbBPlayRatio_0 });
            __CNYLst_OITLine.Add(new Option() { Key = "50.0000", Title = "50%" });
            __CNYLst_OITLine.Add(new Option() { Key = "87.0000", Title = "87%" });

            //-------------------------------------------------------
            //all ratio list for filter list[好E投錢包管理V3]
            __HKDLstAll.Add(new Option() { Key = "-1", Title = Lang.txtAll });
            __HKDLstAll.Add(new Option() { Key = "0", Title = Lang.txtTelbBPlayRatio_0 });
            __HKDLstAll.Add(new Option() { Key = "50.0000", Title = "50%" });
            __HKDLstAll.Add(new Option() { Key = "80.0000", Title = "80%" });
            __HKDLstAll.Add(new Option() { Key = "83.0000", Title = "83%" });
            __HKDLstAll.Add(new Option() { Key = "86.0000", Title = "86%" });
            //__HKDLstAll.AddRange(__HKDCRLst);

            __CNYLstAll.Add(new Option() { Key = "-1", Title = Lang.txtAll });
            __CNYLstAll.Add(new Option() { Key = "0", Title = Lang.txtTelbBPlayRatio_0 });
            __CNYLstAll.Add(new Option() { Key = "50.0000", Title = "50%" });
            __CNYLstAll.Add(new Option() { Key = "85.0000", Title = "85%" });
            __CNYLstAll.Add(new Option() { Key = "87.0000", Title = "87%" });
            __CNYLstAll.Add(new Option() { Key = "88.0000", Title = "88%" });
            //__CNYLstAll.AddRange(__CNYCRLst);

            __AllLst.Add(new Option() { Key = "-1", Title = Lang.txtAll });
            __AllLst.Add(new Option() { Key = "0", Title = Lang.txtTelbBPlayRatio_0 });
            __AllLst.Add(new Option() { Key = "50.0000", Title = "50%" });
            __AllLst.Add(new Option() { Key = "80.0000", Title = "80%" });
            __AllLst.Add(new Option() { Key = "83.0000", Title = "83%" });
            __AllLst.Add(new Option() { Key = "85.0000", Title = "85%" });
            __AllLst.Add(new Option() { Key = "86.0000", Title = "86%" });
            __AllLst.Add(new Option() { Key = "87.0000", Title = "87%" });
            __AllLst.Add(new Option() { Key = "88.0000", Title = "88%" });
        }
    }
}