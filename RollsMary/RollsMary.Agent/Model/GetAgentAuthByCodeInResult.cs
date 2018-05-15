using RollsMary.Share.Resources;
using System;

namespace RollsMary.Agent.AgentService {
    partial class GetAgentSummary_AgentAuthResult {
        public string wHasIVRPwd {
            get { return string.IsNullOrEmpty(wIVRPwd) ? "N" : "Y"; }
        }

        public string wAuOtherRemarkStr {
            get { return Lang.txtRelatedRemark + Environment.NewLine + wAuOtherRemark; }
        }
    }
}
