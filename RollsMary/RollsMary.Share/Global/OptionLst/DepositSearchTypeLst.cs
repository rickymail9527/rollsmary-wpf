using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class DepositSearchTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lst_CHIPSTORE2RPT = new List<Option>();
        private static List<Option> __lstDIJC = new List<Option>();
        private static List<Option> __lstTelB = new List<Option>();
        private static List<Option> __lst_RCHIPTRANRPT = new List<Option>();

        static DepositSearchTypeLst() {
            __lst.Add(new Option() { Key = DepCondSearchType.I.ToString(), Title = Lang.global_txtChipTranTypeI });
            __lst.Add(new Option() { Key = DepCondSearchType.B.ToString(), Title = Lang.txtChipTranTypeB });
            __lst.Add(new Option() { Key = DepCondSearchType.M.ToString(), Title = Lang.txtMSOrder });
            __lst.Add(new Option() { Key = DepCondSearchType.F.ToString(), Title = Lang.txtFMSCard });
            __lst.Add(new Option() { Key = DepCondSearchType.S.ToString(), Title = Lang.txtHSCard });
            __lst.Add(new Option() { Key = DepCondSearchType.C.ToString(), Title = Lang.txtCHSCard });
            __lst.Add(new Option() { Key = DepCondSearchType.H.ToString(), Title = Lang.txtFDeSlip });
            __lst.Add(new Option() { Key = DepCondSearchType.O.ToString(), Title = Lang.txtOpCard });
            //__lst.Add(new Option() { Key = DepCondSearchType.TB.ToString(), Title = Lang.txtCustChipTranTypeTB });
            __lst.Add(new Option() { Key = DepCondSearchType.G.ToString(), Title = Lang.txtGMCard });

            __lst_CHIPSTORE2RPT.Add(new Option() { Key = DepCondSearchType.I.ToString(), Title = Lang.global_txtChipTranTypeI });
            __lst_CHIPSTORE2RPT.Add(new Option() { Key = DepCondSearchType.B.ToString(), Title = Lang.txtChipTranTypeB });
            __lst_CHIPSTORE2RPT.Add(new Option() { Key = DepCondSearchType.M.ToString(), Title = Lang.txtMSOrder });
            __lst_CHIPSTORE2RPT.Add(new Option() { Key = DepCondSearchType.FI.ToString(), Title = Lang.txtFMSCard_I });
            __lst_CHIPSTORE2RPT.Add(new Option() { Key = DepCondSearchType.FY.ToString(), Title = Lang.txtFMSCard_Y });
            __lst_CHIPSTORE2RPT.Add(new Option() { Key = DepCondSearchType.FF.ToString(), Title = Lang.txtFMSCard_F });
            __lst_CHIPSTORE2RPT.Add(new Option() { Key = DepCondSearchType.S.ToString(), Title = Lang.txtHSCard });
            __lst_CHIPSTORE2RPT.Add(new Option() { Key = DepCondSearchType.C.ToString(), Title = Lang.txtCHSCard });
            __lst_CHIPSTORE2RPT.Add(new Option() { Key = DepCondSearchType.H.ToString(), Title = Lang.txtFDeSlip });
            __lst_CHIPSTORE2RPT.Add(new Option() { Key = DepCondSearchType.O.ToString(), Title = Lang.txtOpCard });
            //__lst_CHIPSTORE2RPT.Add(new Option() { Key = DepCondSearchType.TB.ToString(), Title = Lang.txtCustChipTranTypeTB });
            __lst_CHIPSTORE2RPT.Add(new Option() { Key = DepCondSearchType.G.ToString(), Title = Lang.txtGMCard });

            __lstDIJC.Add(new Option() { Key = DepCondSearchType.I.ToString(), Title = Lang.global_txtChipTranTypeI });
            __lstDIJC.Add(new Option() { Key = DepCondSearchType.B.ToString(), Title = Lang.txtChipTranTypeB });
            __lstDIJC.Add(new Option() { Key = DepCondSearchType.F.ToString(), Title = Lang.txtFMSCard });

            __lstTelB.Add(new Option() { Key = DepCondSearchType.I.ToString(), Title = Lang.global_txtChipTranTypeI });
            __lstTelB.Add(new Option() { Key = DepCondSearchType.B.ToString(), Title = Lang.txtChipTranTypeB });
            __lstTelB.Add(new Option() { Key = DepCondSearchType.M.ToString(), Title = Lang.txtMSOrder });
            __lstTelB.Add(new Option() { Key = DepCondSearchType.FI.ToString(), Title = Lang.txtFMSCard });
            __lstTelB.Add(new Option() { Key = DepCondSearchType.S.ToString(), Title = Lang.txtHSCard });
            __lstTelB.Add(new Option() { Key = DepCondSearchType.H.ToString(), Title = Lang.txtFDeSlip });
            //__lstTelB.Add(new Option() { Key = DepCondSearchType.TB.ToString(), Title = Lang.txtCustChipTranTypeTB });


            __lst_RCHIPTRANRPT.Add(new Option() { Key = DepCondSearchType.I.ToString(), Title = Lang.global_txtChipTranTypeI });
            __lst_RCHIPTRANRPT.Add(new Option() { Key = DepCondSearchType.B.ToString(), Title = Lang.txtChipTranTypeB });
            __lst_RCHIPTRANRPT.Add(new Option() { Key = DepCondSearchType.M.ToString(), Title = Lang.txtMSOrder });
            __lst_RCHIPTRANRPT.Add(new Option() { Key = DepCondSearchType.F.ToString(), Title = Lang.txtFMSCard });
            __lst_RCHIPTRANRPT.Add(new Option() { Key = DepCondSearchType.S.ToString(), Title = Lang.txtHSCard });

            if (!Share.Global.SysInfo.IsTelB) {
                __lst_RCHIPTRANRPT.Add(new Option() { Key = DepCondSearchType.C.ToString(), Title = Lang.txtCHSCard });
            }

            __lst_RCHIPTRANRPT.Add(new Option() { Key = DepCondSearchType.H.ToString(), Title = Lang.txtFDeSlip });

            if (!Share.Global.SysInfo.IsTelB) {
                __lst_RCHIPTRANRPT.Add(new Option() { Key = DepCondSearchType.O.ToString(), Title = Lang.txtOpCard });
            }
            //__lst_RCHIPTRANRPT.Add(new Option() { Key = DepCondSearchType.TB.ToString(), Title = Lang.txtCustChipTranTypeTB });

            if (!Share.Global.SysInfo.IsTelB) {
                __lst_RCHIPTRANRPT.Add(new Option() { Key = DepCondSearchType.G.ToString(), Title = Lang.txtGMCard });
            }

        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsDIJC { get { return __lstDIJC; } }

        public static List<Option> OptionsTelB { get { return __lstTelB; } }
        public static List<Option> OptionsCHIPSTORE2RPT { get { return __lst_CHIPSTORE2RPT; } }
        public static List<Option> OptionsRCHIPTRANRPT { get { return __lst_RCHIPTRANRPT; } }
    }
}