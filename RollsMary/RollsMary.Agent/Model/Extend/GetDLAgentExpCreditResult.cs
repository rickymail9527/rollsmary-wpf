using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Resources;

namespace RollsMary.Agent.AgentService{
    public partial class GetDLAgentExpCreditResult {
        private Share.Helper.Converters.Amount10kConvertor __converter_10K = new Share.Helper.Converters.Amount10kConvertor();
        public string wUnlimitedCredit {
            get {
                if (wExpCreditAmt == -999) {
                    return Lang.txtTrue;
                } else {
                    return Lang.txtFalse;
                }
            }
        }
        public string wExpCreditAmtString
        {
            get {
                if (wExpCreditAmt == -999) {
                    return "";
                } else {
                    return wExpCreditAmt.ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT);
                }
            }
        }
    }
}