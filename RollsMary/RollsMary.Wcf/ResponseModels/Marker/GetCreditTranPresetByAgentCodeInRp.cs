using RollsMary.Data.DataContext.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetCreditTranPresetByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetCreditTranPresetByAgentCodeInResult> wLst { get; set; }
    }
}