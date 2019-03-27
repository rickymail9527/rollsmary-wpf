using RollsMary.Data.DataContext.PlaceContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetPlaceShiftRp : BaseListRp {

        [DataMember]
        public List<GetPlaceShiftResult> wLst { get; set; }
    }
}