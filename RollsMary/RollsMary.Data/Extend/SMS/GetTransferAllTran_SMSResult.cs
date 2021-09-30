using RollsMary.Data.DataContext.SMSContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.SMSContext {
    public partial class GetTransferAllTran_SMSResult  {
        private string _wSubTypeGrp;
        [DataMember]
        public string wSubTypeGrp {
            get {
                switch (wSubType) {
                    case "STORE_C":
                    case "WIN_C":
                    case "WIN":
                    case "STORE_C_N":
                    case "WIN_C_N":
                    case "WIN_N":
                        return "STORE_C";
                    case "STORE_CC":
                    case "STORE_CH":
                    case "WIN_R":
                    case "STORE_CC_N":
                    case "STORE_CH_N":
                    case "WIN_R_N":
                    case "CHIP_DIS":
                        return "STORE_CC";
                    default:
                        return wSubType;
                }
            }
            set { _wSubTypeGrp = value; }
        }

     
    }
}
