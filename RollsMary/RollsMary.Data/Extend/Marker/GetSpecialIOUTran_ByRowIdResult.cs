using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.DataContext.MarkerContext
{
    public partial class GetSpecialIOUTran_ByRowIdResult
    {
        [DataMember]
        public decimal wTotPenaltyRtn
        {
            get
            {
                return (wAmount ?? 0) + (wPenaltyRtnAmount ?? 0);
            }
            set { }
        }

        [DataMember]
        public string wTxtPenaltyM
        {
            get
            {
                if(wIOUType == "IOU"){
                    return Lang.txtPenaltyM;
                }
                else {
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
    }
}
