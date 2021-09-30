using RollsMary.Share.Resources;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.ReportContext {
    public partial class GetMthEndRpt_V2Result {
        public decimal? wAllRoll {
            get { return (wC_Roll ?? 0) + (wS_Roll ?? 0) + (wI_Roll ?? 0) + (wCI_Roll ?? 0) + (wMI_Roll ?? 0); }
            private set {; }
        }

        public decimal? wAllDrink {
            get { return (wC_Drink ?? 0) + (wS_Drink ?? 0) + (wI_Drink ?? 0) + (wCI_Drink ?? 0) + (wMI_Drink ?? 0); }
            private set {; }
        }

        //private decimal? _wAllComm = 0;
        //public decimal? wAllComm {
        //    get { return (wC_Comm ?? 0) + (wS_Comm ?? 0) + (wI_Comm ?? 0) + (wCI_Comm ?? 0); }
        //    set { _wAllComm = value; }
        //}

        public decimal? wDrinkRemainSum {
            get;
            set;
        }

        public decimal? wTOTIOU_Comm_Real {
            get { return (wTOTIOU_Comm ?? 0) + ((wCI_CommToComp ?? 0) * -1); }
            private set {; }
        }

        public string wDrinkGrpText {
            get {
                if (wDrinkGrp == null) return "";
                if (wDrinkGrp == 0) return "(通用積分)";
                if (wDrinkGrp == 1) return "(不通用積分)";
                return "";
            }
            private set {; }
        }

        public string wSettleLevelText {
            get {
                if (wSettleLevel == null) return "";
                //if (wSettleLevel == 0) return Lang.txtSelf;
                if (wSettleLevel == 3) return Lang.txtBeforeSettleLevelText + Lang.global_txtAgentTypeShare;
                if (wSettleLevel == 4) return Lang.txtBeforeSettleLevelText + Lang.wUpperAgent1;
                if (wSettleLevel == 5) return Lang.txtBeforeSettleLevelText + Lang.wUpperAgent2;
                if (wSettleLevel == 6) return Lang.txtBeforeSettleLevelText + Lang.wUpperAgent3;
                if (wSettleLevel == 7) return Lang.txtBeforeSettleLevelText + Lang.wAgent;
                if (wSettleLevel == 98) return Lang.txtSettleLevel98Text;
                if (wSettleLevel == 99) return Lang.txtBeforeSettleLevelText + Lang.txtOtherCodeIn1;
                return "";
            }
            private set {; }
        }

    }
}