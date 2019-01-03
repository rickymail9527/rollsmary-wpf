using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.DataContext.BaseContext {
    public partial class GetSpecialIOUTran_Base_PrintDataResult {
        [DataMember]
        public decimal wTotPenaltyRtn {
            get {
                return (wAmount ?? 0) + (wPenaltyRtnAmount ?? 0);
            }
            set { }
        }
        [DataMember]
        public string wTxtPenaltyM {
            get {
                if (wIOUType == "IOU") {
                    return Lang.txtPenaltyM;
                } else {
                    return "";
                }
            }
            set { }
        }
        [DataMember]
        public string wChipTranTranTypeCR {
            get {
                return Lang.ChipTranTranTypeCR;

            }
            set { }
        }
        [DataMember]
        public string wTxtRemark {
            get {
                return String.Format("{0}: {1}", Lang.wRemark, wBorrower);
            }
            set { }
        }
        [DataMember]
        public string wTxtReturnType {
            get {
                return IOUReturnTypeOptLst.Options.Where(x => x.Key == wReturnType).Select(x => x.Title).FirstOrDefault();
            }
            set { }
        }
    }
}
