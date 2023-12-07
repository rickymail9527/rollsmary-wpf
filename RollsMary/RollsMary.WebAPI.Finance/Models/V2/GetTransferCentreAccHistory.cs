using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
	
	public class GetTransferCentreAccHistoryRt : BaseRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }
    }
	
    public class GetTransferCentreAccHistoryRp {
        private List<TransferCentreHistoryAccListModel> _Lst = new List<TransferCentreHistoryAccListModel>();

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn_From { get; set; }

        [JsonProperty(PropertyName = "dataList")]
        public List<TransferCentreHistoryAccListModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }


    public class TransferCentreHistoryAccListModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn_To { get; set; }

        [JsonProperty(PropertyName = "agentLoginId")]
        public string AgentCodeOld_To { get; set; }

        [JsonProperty(PropertyName = "isFriend")]
        public string IsAgentFriend { get; set; }

        [JsonProperty(PropertyName = "agentCNameFriend")]
        public string AgentCName_To { get; set; }

    }
}