using System.Runtime.Serialization;
using RollsMary.Data.DataContext.MarkerContext;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetCreditTranPresetByRowIDRp : BaseListRp {
        [DataMember]
        public List<GetCreditTranPresetByRowIDResult> wLst { get; set; }
    }
}