using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class SetPlaceNotifyTranRp : BaseRp {
        [DataMember]
        public List<SetPlaceNotifyTranResult> wLst { get; set; }
    }
}