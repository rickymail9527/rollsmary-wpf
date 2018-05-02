using Newtonsoft.Json;
using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetEasyBetMthEndInfoRp : BaseListRp {

        [JsonProperty(PropertyName = "dataList")]
        public List<SCM_GetTelebetTranInfo_EasyBetResult> wLst { get; set; }
    }
}