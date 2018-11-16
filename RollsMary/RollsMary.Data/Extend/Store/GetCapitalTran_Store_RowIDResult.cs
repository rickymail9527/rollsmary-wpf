using RollsMary.Share.Resources;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.StoreContext {

    public partial class GetCapitalTran_Store_RowIDResult {
        [DataMember]
        public string wTxtRemark {
            get {
                return Lang.wRemark + ":";
            }
            set { }
        }

        [DataMember]
        public string wTxtWithdraw {
            get {
                if (wTranType == "CR") {
                    return Lang.ChipTranTranTypeCR;
                }
                else {
                    return "";
                }
            }
            set { }
        }

        [DataMember]
        public string wTxtGrpTotAmt {
            get {
                return String.Format("{0}:{1:#,##0.####}{2}", Lang.txtChipTranCompanyTotalAmount, wGrpTotAmt / 10000, Lang.tenk);
            }
            set { }
        }

        [DataMember]
        public string wTxtBarcodeText {
            get {
                switch (wType) {
                    case 'M':
                        return wAgentCode + Lang.global_txtCapitalTranM;
                    case 'F':
                        return wAgentCode + Lang.txtCapitalTranF;
                    case 'Y':
                        return wAgentCode + Lang.txtCapitalTranY;
                    case 'S':
                        return wAgentCode + Lang.txtCapitalTranS;
                    case 'C':
                        return wAgentCode + Lang.txtCapitalTranC;
                    case 'H':
                        return wAgentCode + Lang.global_txtCapitalTranH;
                    case 'O':
                        return wAgentCode + Lang.txtCapitalTranO;
                    default:
                        return wAgentCode + Lang.global_txtCapitalTranM;
                }
            }
            set { }
        }
    }
}