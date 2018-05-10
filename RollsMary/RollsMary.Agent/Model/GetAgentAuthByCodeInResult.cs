using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Agent.AgentService {
    partial class GetAgentSummary_AgentAuthResult {
        public string wHasIVRPwd {
            get { return string.IsNullOrEmpty(wIVRPwd) ? "N" : "Y"; }
        } 
    }
}
