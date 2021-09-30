using Newtonsoft.Json;
using System.Collections.Generic;
namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    /// 18.6.4 Get Agent Profile CreditSet  List  下線獨立戶口設置 （批額設定）
    /// </summary>
    public class GetAgentProfileCreditSetListRp : ResponseBaseModel {
        private GetAgentProfileCreditSetDataModel _data = new GetAgentProfileCreditSetDataModel();
        [JsonProperty(PropertyName = "data")]
        public GetAgentProfileCreditSetDataModel Data { get { return _data; } set { _data = value; } }
    }
    public class GetAgentProfileCreditSetDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        private List<GetAgentProfileCreditSetListModel> _List = new List<GetAgentProfileCreditSetListModel>();
        [JsonProperty(PropertyName = "list")]
        public List<GetAgentProfileCreditSetListModel> List { get { return _List; } set { _List = value; } }


    }
    public class GetAgentProfileCreditSetListModel {
        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "highestCreditAmt")]
        public decimal? HighestCreditAmt { get; set; }

        [JsonProperty(PropertyName = "creditAmtTemp")]
        public decimal? CreditAmtTemp { get; set; }

        [JsonProperty(PropertyName = "creditStatus")]
        public string CreditStatus { get; set; }
    }
}