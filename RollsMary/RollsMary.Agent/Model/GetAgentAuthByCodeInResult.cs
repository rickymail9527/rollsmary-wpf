using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;

namespace RollsMary.Agent.AgentService {
    partial class GetAgentSummary_AgentAuthResult {
        public string wHasIVRPwd {
            get { return string.IsNullOrEmpty(wIVRPwd) ? "N" : "Y"; }
        }

        public string wAuOtherRemarkStr {
            get { return Lang.txtRelatedRemark + Environment.NewLine + wAuOtherRemark; }
        }

        //public ObservableCollection<string> wRoomAuthDataList { get; set; }

        //public ObservableCollection<string> wExpAuthDataList { get; set; }

        public string wExpAuthDataStr { get; set; }

        public string wCageAuthDataStr { get; set; }
    }
}
