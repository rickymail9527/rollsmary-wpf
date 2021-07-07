using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class SourceTypeOptLst {
        private static List<Option> __lst = new List<Option>();

        static SourceTypeOptLst() {

            __lst.Add(new Option() { Key = "CASH", Title = Lang.txtCash_New });
            __lst.Add(new Option() { Key = "CASH_CHIP", Title = Lang.txtCashTypeCC_New });


            __lst.Add(new Option() { Key = "STORE_C", Title = Lang.txtCash });
            __lst.Add(new Option() { Key = "STORE_CC", Title = Lang.txtCashTypeCC });
            __lst.Add(new Option() { Key = "STORE_CH", Title = Lang.txtCashierCheck });
            __lst.Add(new Option() { Key = "WIN", Title = Lang.typeChip_Win });
            __lst.Add(new Option() { Key = "WIN_R", Title = Lang.txtRemittanceTran });
            __lst.Add(new Option() { Key = "WIN_C", Title = Lang.txtCommission });

            __lst.Add(new Option() { Key = "STORE_C_N", Title = Lang.txtCash_New });
            __lst.Add(new Option() { Key = "STORE_CC_N", Title = Lang.txtCashTypeCC_New });
            __lst.Add(new Option() { Key = "STORE_CH_N", Title = Lang.txtCashierCheck_New });
            __lst.Add(new Option() { Key = "WIN_N", Title = Lang.typeChip_Win_New });
            __lst.Add(new Option() { Key = "WIN_R_N", Title = Lang.txtRemittanceTran_New });
            __lst.Add(new Option() { Key = "WIN_C_N", Title = Lang.txtCommission_New });

            __lst.Add(new Option() { Key = "CHIP_DIS", Title = Lang.txtDiscountChip });

            __lst.Add(new Option() { Key = "CAPITAL", Title = Lang.RollSourceType_CAPITAL });
            __lst.Add(new Option() { Key = "CAPITAL_M", Title = Lang.RollSourceType_CAPITAL_M });
            __lst.Add(new Option() { Key = "MTHINT", Title = Lang.RollSourceType_MTHINT });
            __lst.Add(new Option() { Key = "MTHINT_M", Title = Lang.RollSourceType_MTHINT_M });
            __lst.Add(new Option() { Key = "MASTER", Title = Lang.RollSourceType_MASTER });
            __lst.Add(new Option() { Key = "CREDIT", Title = Lang.RollSourceType_CREDIT });
            __lst.Add(new Option() { Key = "CIO", Title = Lang.RollSourceType_CIO });
            __lst.Add(new Option() { Key = "IOU", Title = Lang.RollSourceType_IOU });
            __lst.Add(new Option() { Key = "HOLD_STORE", Title = Lang.RollSourceType_HOLD_STORE });
            __lst.Add(new Option() { Key = "HOLD_COMM", Title = Lang.RollSourceType_HOLD_COMM });
            __lst.Add(new Option() { Key = "TIMELY", Title = Lang.RollSourceType_TIMELY });
            __lst.Add(new Option() { Key = "POKER", Title = Lang.RollSourceType_POKER });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
