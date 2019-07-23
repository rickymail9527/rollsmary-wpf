using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class SetOpenTranRequestRp : BaseListRp {
        [DataMember]
        public List<SetOpenTranRequestResult> wLst { get; set; }
    }
}