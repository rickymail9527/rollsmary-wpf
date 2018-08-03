using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Financial {

    public class FinancialTypeComboLst {

        private static List<FinancialTypeComboModel> __lst = new List<FinancialTypeComboModel>();

        static FinancialTypeComboLst() {
            // 存款
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "DEPOSIT", wTranType = "CHIPB", wActionType = "CASH", wActionDefault = "CASH" });
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "DEPOSIT", wTranType = "CHIPI", wActionType = "NNCHIP", wActionDefault = "NNCHIP" });
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "DEPOSIT", wTranType = "MTHINTEREST", wActionType = "CASH", wActionDefault = "CASH" });
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "DEPOSIT", wTranType = "CAPITAL", wActionType = "CASH", wActionDefault = "CASH" });
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "DEPOSIT", wTranType = "FREEZE", wActionType = "CASH", wActionDefault = "CASH" });
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "DEPOSIT", wTranType = "HOLD", wActionType = "CASH", wActionDefault = "CASH" });
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "DEPOSIT", wTranType = "GROUPM", wActionType = "CASH", wActionDefault = "CASH" });

            //提款 -> 存卡
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "WITHDRAWAL", wTranType = "CHIPB", wActionType = "CASH", wActionDefault = "CASH" });
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "WITHDRAWAL", wTranType = "CHIPB", wActionType = "REPAYMENT", wActionDefault = "CASH" });
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "WITHDRAWAL", wTranType = "CHIPB", wActionType = "MTHINTEREST", wActionDefault = "CASH" });
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "WITHDRAWAL", wTranType = "CHIPB", wActionType = "CAPITAL", wActionDefault = "CASH" });
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "WITHDRAWAL", wTranType = "CHIPB", wActionType = "FREEZE", wActionDefault = "CASH" });

            //提款 -> 存單
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "WITHDRAWAL", wTranType = "CHIPI", wActionType = "NNCHIP", wActionDefault = "NNCHIP" });
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "WITHDRAWAL", wTranType = "CHIPI", wActionType = "REPAYMENT", wActionDefault = "NNCHIP" });

            //提款 -> 月息單
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "WITHDRAWAL", wTranType = "MTHINTEREST", wActionType = "CASH", wActionDefault = "CASH" });
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "WITHDRAWAL", wTranType = "MTHINTEREST", wActionType = "REPAYMENT", wActionDefault = "CASH" });
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "WITHDRAWAL", wTranType = "MTHINTEREST", wActionType = "CHIPB", wActionDefault = "CASH" });
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "WITHDRAWAL", wTranType = "MTHINTEREST", wActionType = "CAPITAL", wActionDefault = "CASH" });
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "WITHDRAWAL", wTranType = "MTHINTEREST", wActionType = "FREEZE", wActionDefault = "CASH" });

            //提款 -> 股本卡
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "WITHDRAWAL", wTranType = "CAPITAL", wActionType = "CASH", wActionDefault = "CASH" });
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "WITHDRAWAL", wTranType = "CAPITAL", wActionType = "REPAYMENT", wActionDefault = "CASH" });
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "WITHDRAWAL", wTranType = "CAPITAL", wActionType = "CHIPB", wActionDefault = "CASH" });
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "WITHDRAWAL", wTranType = "CAPITAL", wActionType = "MTHINTEREST", wActionDefault = "CASH" });
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "WITHDRAWAL", wTranType = "CAPITAL", wActionType = "FREEZE", wActionDefault = "CASH" });

            //提款 -> 凍M卡
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "WITHDRAWAL", wTranType = "FREEZE", wActionType = "REPAYMENT", wActionDefault = "REPAYMENT" });
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "WITHDRAWAL", wTranType = "FREEZE", wActionType = "CHIPB", wActionDefault = "REPAYMENT" });

            //提款 -> 凍結存款單
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "WITHDRAWAL", wTranType = "HOLD", wActionType = "", wActionDefault = "" });

            //提款 -> 暫存/未取
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "WITHDRAWAL", wTranType = "IOUSTORE", wActionType = "CASH", wActionDefault = "CASH" });
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "WITHDRAWAL", wTranType = "IOUSTORE", wActionType = "CHIPB", wActionDefault = "CASH" });

            //提款 -> 團M
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "WITHDRAWAL", wTranType = "GROUPM", wActionType = "CASH", wActionDefault = "CASH" });

            //轉帳 
            __lst.Add(new FinancialTypeComboModel() { wServiceType = "TRANSFER", wTranType = "CHIPB", wActionType = "", wActionDefault = "" });


        }

        public static List<FinancialTypeComboModel> Options { get { return __lst; } }

    }
}