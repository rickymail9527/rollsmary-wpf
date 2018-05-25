using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.AgentContext {

    public partial class GetAgentSummaryResult {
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