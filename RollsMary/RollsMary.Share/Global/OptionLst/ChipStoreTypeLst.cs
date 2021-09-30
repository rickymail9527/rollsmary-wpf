using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class ChipStoreTypeLst {
        private static List<Option> __lstB = new List<Option>();
        private static List<Option> __lstI = new List<Option>();
        private static List<Option> __lstB_REPAYMENT = new List<Option>();
        private static List<Option> __lstI_REPAYMENT = new List<Option>();
        private static List<Option> __lstO_REPAYMENT = new List<Option>();
        private static List<Option> __lst_REPAYMENT_DICJ = new List<Option>();
        private static List<Option> __lst_REPAYMENT = new List<Option>();
        private static List<Option> __lst_FundSource = new List<Option>();

        private static List<Option> __lst_ALL = new List<Option>();

        static ChipStoreTypeLst() {

            //For Transfer Centre Display
            //__lst_ALL.Add(new Option() { Key = "STORE_C", Title = Lang.typeChip_StoreC });
            //__lst_ALL.Add(new Option() { Key = "WIN", Title = Lang.typeChip_Win });

            __lst_ALL.Add(new Option() { Key = "STORE_C", Title = Lang.txtCash });
            __lst_ALL.Add(new Option() { Key = "STORE_CC", Title = Lang.txtCashTypeCC });
            __lst_ALL.Add(new Option() { Key = "STORE_CH", Title = Lang.txtCashierCheck });
            __lst_ALL.Add(new Option() { Key = "WIN", Title = Lang.typeChip_Win });
            __lst_ALL.Add(new Option() { Key = "WIN_R", Title = Lang.txtRemittanceTran });
            __lst_ALL.Add(new Option() { Key = "WIN_C", Title = Lang.txtCommission });

            __lst_ALL.Add(new Option() { Key = "STORE_C_N", Title = Lang.txtCash_New });
            __lst_ALL.Add(new Option() { Key = "STORE_CC_N", Title = Lang.txtCashTypeCC_New });
            __lst_ALL.Add(new Option() { Key = "STORE_CH_N", Title = Lang.txtCashierCheck_New });
            __lst_ALL.Add(new Option() { Key = "WIN_N", Title = Lang.typeChip_Win_New });
            __lst_ALL.Add(new Option() { Key = "WIN_R_N", Title = Lang.txtRemittanceTran_New });
            __lst_ALL.Add(new Option() { Key = "WIN_C_N", Title = Lang.txtCommission_New });

            __lst_ALL.Add(new Option() { Key = "CHIP_DIS", Title = Lang.txtDiscountChip });

            __lst_ALL.Add(new Option() { Key = "STORE_M", Title = Lang.typeChip_StoreM });
            __lst_ALL.Add(new Option() { Key = "R", Title = Lang.txtMarkerReturnTypeR });
            __lst_ALL.Add(new Option() { Key = "M", Title = Lang.txtMarkerReturnTypeM });
            __lst_ALL.Add(new Option() { Key = "C", Title = Lang.txtMarkerReturnTypeC });
            __lst_ALL.Add(new Option() { Key = "W", Title = Lang.txtMarkerReturnTypeW });
            __lst_ALL.Add(new Option() { Key = "S", Title = Lang.txtMarkerReturnTypeS });
            __lst_ALL.Add(new Option() { Key = "T", Title = Lang.txtMarkerReturnTypeT });

            //=======================================================================================

            __lstB.Add(new Option() { Key = "STORE_C", Title = Lang.typeChip_StoreC });
            __lstB.Add(new Option() { Key = "WIN", Title = Lang.typeChip_Win });

            __lstI.Add(new Option() { Key = "STORE_M", Title = Lang.typeChip_StoreM });
            __lstI.Add(new Option() { Key = "STORE_C", Title = Lang.typeChip_StoreC });

            __lst_REPAYMENT.Add(new Option() { Key = "R", Title = Lang.txtMarkerReturnTypeR });
            __lst_REPAYMENT.Add(new Option() { Key = "M", Title = Lang.txtMarkerReturnTypeM });
            __lst_REPAYMENT.Add(new Option() { Key = "C", Title = Lang.txtMarkerReturnTypeC });
            __lst_REPAYMENT.Add(new Option() { Key = "W", Title = Lang.txtMarkerReturnTypeW });
            __lst_REPAYMENT.Add(new Option() { Key = "S", Title = Lang.txtMarkerReturnTypeS });
            __lst_REPAYMENT.Add(new Option() { Key = "T", Title = Lang.txtMarkerReturnTypeT });

            //存卡回M
            __lstB_REPAYMENT.Add(new Option() { Key = "C", Title = Lang.txtMarkerReturnTypeC });
            __lstB_REPAYMENT.Add(new Option() { Key = "W", Title = Lang.txtMarkerReturnTypeW });
            __lstB_REPAYMENT.Add(new Option() { Key = "T", Title = Lang.txtMarkerReturnTypeT });

            //存單回M
            __lstI_REPAYMENT.Add(new Option() { Key = "R", Title = Lang.txtMarkerReturnTypeR });
            __lstI_REPAYMENT.Add(new Option() { Key = "W", Title = Lang.txtMarkerReturnTypeW });

            //其他...
            __lstO_REPAYMENT.Add(new Option() { Key = "C", Title = Lang.txtMarkerReturnTypeC });

            //DICJ
            __lst_REPAYMENT_DICJ.Add(new Option() { Key = "C", Title = Lang.txtMarkerReturnTypeC });
            __lst_REPAYMENT_DICJ.Add(new Option() { Key = "W", Title = Lang.txtMarkerReturnTypeW });


            __lst_FundSource.Add(new Option() { Key = "STORE_C", Title = Lang.txtCash });
            __lst_FundSource.Add(new Option() { Key = "STORE_CC", Title = Lang.txtCashTypeCC });
            __lst_FundSource.Add(new Option() { Key = "STORE_CH", Title = Lang.txtCashierCheck });
            __lst_FundSource.Add(new Option() { Key = "WIN", Title = Lang.typeChip_Win });
            __lst_FundSource.Add(new Option() { Key = "WIN_R", Title = Lang.txtRemittanceTran });
            __lst_FundSource.Add(new Option() { Key = "WIN_C", Title = Lang.txtCommission });

            __lst_FundSource.Add(new Option() { Key = "STORE_C_N", Title = Lang.txtCash_New });
            __lst_FundSource.Add(new Option() { Key = "STORE_CC_N", Title = Lang.txtCashTypeCC_New });
            __lst_FundSource.Add(new Option() { Key = "STORE_CH_N", Title = Lang.txtCashierCheck_New });
            __lst_FundSource.Add(new Option() { Key = "WIN_N", Title = Lang.typeChip_Win_New });
            __lst_FundSource.Add(new Option() { Key = "WIN_R_N", Title = Lang.txtRemittanceTran_New });
            __lst_FundSource.Add(new Option() { Key = "WIN_C_N", Title = Lang.txtCommission_New });
            __lst_FundSource.Add(new Option() { Key = "CHIP_DIS", Title = Lang.txtDiscountChip });

        }

        public static List<Option> Options_B {
            get {
                foreach (var item in __lstB) {
                    item.IsEnabled = true;
                }
                return __lstB;
            }
        }

        public static List<Option> Options_I {
            get {
                foreach (var item in __lstI) {
                    item.IsEnabled = true;
                }
                return __lstI;
            }

        }

        public static List<Option> Options_B_REPAYMENT {
            get {
                foreach (var item in __lstB_REPAYMENT) {
                    item.IsEnabled = true;
                }
                return __lstB_REPAYMENT;
            }

        }

        public static List<Option> Options_I_REPAYMENT {
            get {
                foreach (var item in __lstI_REPAYMENT) {
                    item.IsEnabled = true;
                }
                return __lstI_REPAYMENT;
            }
        }

        public static List<Option> Options_O_REPAYMENT {
            get {
                foreach (var item in __lstO_REPAYMENT) {
                    item.IsEnabled = true;
                }
                return __lstO_REPAYMENT;
            }
        }


        public static List<Option> Option_REPAYMENT_DICJ {
            get {
                foreach (var item in __lst_REPAYMENT_DICJ) {
                    item.IsEnabled = true;
                }
                return __lst_REPAYMENT_DICJ;
            }
        }

        public static List<Option> Options_REPAYMENT {
            get {
                foreach (var item in __lst_REPAYMENT) {
                    item.IsEnabled = true;
                }
                return __lst_REPAYMENT;
            }
        }
        public static List<Option> Options_FundSource {
            get {
                return __lst_FundSource;
            }
        }


        public static List<Option> Options_ALL {
            get {
                return __lst_ALL;
            }
        }
    }
}