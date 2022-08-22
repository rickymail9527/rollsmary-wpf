using System;
using RollsMary.Share.Resources;

namespace RollsMary.Agent.AgentService {
    public partial class GetAgentCommentResult {
        public string wRemark {
            get { return this.wContent + Environment.NewLine + Lang.wHandleBy + ":" + this.wCrtCName; }
        }
    }
}
