using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetRollTranDtlByTranV2Rp : BaseListRp {
        [DataMember]
        public List<GetRollTranDtlByTranV2Result> wLst { get; set; }
    }
}