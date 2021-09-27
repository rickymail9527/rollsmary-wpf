using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentTotalCommissionRt : BaseRt {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public String AgentCodeIn { get; set; }


    }

    public class GetAgentTotalCommissionApiRt : BaseReq {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public String AgentCodeIn { get; set; }
    }

    public class GetAgentTotalCommissionRp : BaseReponseModel {
        private List<GetAgentTotalCommissionModel> _Lst = new List<GetAgentTotalCommissionModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<GetAgentTotalCommissionModel> Lst { get { return _Lst; } set { _Lst = value; } }


    }

    public class GetAgentTotalCommissionModel {
        [JsonProperty(PropertyName = "prevComm_TotalHKD")]
        public decimal PrevCommTotalHKD { get; set; }

        [JsonProperty(PropertyName = "currComm_TotalHKD")]
        public decimal CurrCommTotalHKD { get; set; }

    }

    public class GetAgentTotalCommissionResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<GetAgentTotalCommissionModel> Result { get; set; }
    }



}