using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.CreditControlContext {

    public partial class GetCreditControlAgentResult {
        private int _wRatioAgent;
        [DataMember]
        public int wRatioAgent {
            get {
                return (wRatioGambler ?? 0) == 0 ? 0 : 100 - (wRatioGambler ?? 0);
            }

            set {
                _wRatioAgent = value;
            }
        }

    }
}