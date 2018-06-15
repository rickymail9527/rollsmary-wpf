using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.CreditControlContext {

    public partial class GetCreditControlAgentListV2Result {
        private string _wTitle;
        private decimal _wIOUExcludeFrozenAmtHKD;

        [DataMember]
        public string wTitle {
            get { return string.Format("{0} {1}", wAgentCode_Display, wAgentCName); }
            set { _wTitle = value; }
        }

        [DataMember]
        public decimal wIOUExcludeFrozenAmtHKD {
            get { return (wAmountHKD ?? 0) - (wIsFreezedAmtHKD ?? 0); }
            set { _wIOUExcludeFrozenAmtHKD = value; }
        }
    }
}