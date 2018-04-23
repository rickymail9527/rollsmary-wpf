using RollsMary.Share.Resources;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.StoreContext {

    public partial class GetChipTran_RowIDResult {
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
                if(wTranType == "CR") {
                    return Lang.ChipTranTranTypeCR;
                }
                else {
                    return "";
                }   
            }
            set { }
        }

        [DataMember]
        public string wTxtGrpTotAmt_Cash {
            get {
                return String.Format("{0}:{1:#,##0.####}{2}", Lang.txtChipTranCompanyTotalAmount, (wGrpTotAmt_Cash??0) / 10000, Lang.tenk ) ;
            }
            set { }
        }
    }
}