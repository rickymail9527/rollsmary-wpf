using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Financial {

    public class FinancialDisplayLst {

        private static List<FinancialDisplayModel> __lst = new List<FinancialDisplayModel>();

        static FinancialDisplayLst() {

            //**************************要加請加係最後......*******************************

            //__lst.Add(new FinancialDisplayModel() { DisplayType = FinancialDisplayType.ALL, wServiceType = new string[] { "WITHDRAWAL", "DEPOSIT", "TRANSFER" }, wTranType = new string[] { "CHIPB", "CHIPI", "HOLD", "IOUSTORE" } });
            __lst.Add(new FinancialDisplayModel() { DisplayType = FinancialDisplayType.ALL, wServiceType = new string[] { "WITHDRAWAL", "DEPOSIT", "TRANSFER" }, wTranType = new string[] { "CHIPB", "CHIPI", "MTHINTEREST", "CAPITAL", "FREEZE", "HOLD", "IOUSTORE", "GROUPM" } });

            __lst.Add(new FinancialDisplayModel() { DisplayType = FinancialDisplayType.CHIP_B, wServiceType = new string[] { "WITHDRAWAL", "DEPOSIT" }, wTranType = new string[] { "CHIPB" } });
            
            __lst.Add(new FinancialDisplayModel() { DisplayType = FinancialDisplayType.CHIP_I, wServiceType = new string[] { "WITHDRAWAL", "DEPOSIT" }, wTranType = new string[] { "CHIPI" } });
            __lst.Add(new FinancialDisplayModel() { DisplayType = FinancialDisplayType.CHIP_I_DEPOSIT, wServiceType = new string[] { "DEPOSIT" }, wTranType = new string[] { "CHIPI" } });
            __lst.Add(new FinancialDisplayModel() { DisplayType = FinancialDisplayType.CHIP_I_WITHDRAWAL, wServiceType = new string[] { "WITHDRAWAL" }, wTranType = new string[] { "CHIPI" } });

            __lst.Add(new FinancialDisplayModel() { DisplayType = FinancialDisplayType.MTHINTEREST_DEPOSIT, wServiceType = new string[] { "DEPOSIT" }, wTranType = new string[] { "MTHINTEREST" } });
            __lst.Add(new FinancialDisplayModel() { DisplayType = FinancialDisplayType.MTHINTEREST_WITHDRAWAL, wServiceType = new string[] { "WITHDRAWAL" }, wTranType = new string[] { "MTHINTEREST" } });

            __lst.Add(new FinancialDisplayModel() { DisplayType = FinancialDisplayType.CAPITAL_DEPOSIT, wServiceType = new string[] { "DEPOSIT" }, wTranType = new string[] { "CAPITAL" } });
            __lst.Add(new FinancialDisplayModel() { DisplayType = FinancialDisplayType.CAPITAL_WITHDRAWAL, wServiceType = new string[] { "WITHDRAWAL" }, wTranType = new string[] { "CAPITAL" } });

            __lst.Add(new FinancialDisplayModel() { DisplayType = FinancialDisplayType.HOLD_DEPOSIT, wServiceType = new string[] { "DEPOSIT" }, wTranType = new string[] { "HOLD" } });
            __lst.Add(new FinancialDisplayModel() { DisplayType = FinancialDisplayType.HOLD_WITHDRAWAL, wServiceType = new string[] { "WITHDRAWAL" }, wTranType = new string[] { "HOLD" } });

            __lst.Add(new FinancialDisplayModel() { DisplayType = FinancialDisplayType.FREEZE, wServiceType = new string[] { "WITHDRAWAL", "DEPOSIT" }, wTranType = new string[] { "FREEZE" } });

            __lst.Add(new FinancialDisplayModel() { DisplayType = FinancialDisplayType.GROUPM_DEPOSIT, wServiceType = new string[] { "DEPOSIT" }, wTranType = new string[] { "GROUPM" } });
            __lst.Add(new FinancialDisplayModel() { DisplayType = FinancialDisplayType.GROUPM_WITHDRAWAL, wServiceType = new string[] { "WITHDRAWAL" }, wTranType = new string[] { "GROUPM" } });

            __lst.Add(new FinancialDisplayModel() { DisplayType = FinancialDisplayType.ROLLING, wServiceType = new string[] { "WITHDRAWAL" }, wTranType = new string[] { "CHIPB" } });

            __lst.Add(new FinancialDisplayModel() { DisplayType = FinancialDisplayType.REQUEST, wServiceType = new string[] { "WITHDRAWAL", "DEPOSIT", "TRANSFER" }, wTranType = new string[] { "CHIPB", "CHIPI", "MTHINTEREST", "CAPITAL", "FREEZE", "HOLD", "IOUSTORE", "GROUPM" } });


            __lst.Add(new FinancialDisplayModel() { DisplayType = FinancialDisplayType.CHIP_B_DEPOSIT, wServiceType = new string[] { "DEPOSIT" }, wTranType = new string[] { "CHIPB" } });
            __lst.Add(new FinancialDisplayModel() { DisplayType = FinancialDisplayType.CHIP_B_WITHDRAWAL, wServiceType = new string[] { "WITHDRAWAL" }, wTranType = new string[] { "CHIPB" } });
        }

        public static List<FinancialDisplayModel> Options { get { return __lst; } }

    }
}