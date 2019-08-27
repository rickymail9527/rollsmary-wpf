using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using RollsMary.Share.Global.OptionLst;
namespace RollsMary.WebAPI.SUN.Models.ApiCreditApplication
{
    public class GetCreditApplicationListItemRp : GetCreditApplicationBaseRp
    {
        [JsonProperty("agentAccountType")]
        public string AgentAccountType { get; set; }
        [JsonProperty("agentAccountTypeLabel")]
        public List<GetCreditApplicationListItemAgentLabel> AgentAccountTypeLabel { get; set; }
        [JsonProperty("agentType")]
        public string AgentType { get; set; }
        [JsonProperty("agentTypeLabel")]
        public List<GetCreditApplicationListItemAgentLabel> AgentTypeLabel { get; set; }
    }
}