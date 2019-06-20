using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.DataContext.MarkerContext {
    public partial class GetIOUTran_ByRowIDResult {
        [DataMember]
        public decimal wTotPenaltyRtn {
            get {
                return wPenaltyRtnAmount ?? 0;
            }
            set { }
        }

        public string wTxtPenaltyM {
            get {
                if (wIOUType == "IOU") {
                    return Lang.txtPenaltyM;
                }
                else {
                    return "";
                }
            }
            set { }
        }

        public string wChipTranTranTypeCR {
            get {
                return Lang.ChipTranTranTypeCR;

            }
            set { }
        }

        public string wTxtRemark {
            get {
                return String.Format("{0}: {1}", Lang.wRemark, wBorrower);
            }
            set { }
        }
    }
}
