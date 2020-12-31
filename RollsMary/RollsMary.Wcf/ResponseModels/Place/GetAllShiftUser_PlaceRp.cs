using RollsMary.Data.DataContext.PlaceContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetAllShiftUser_PlaceRp : BaseListRp {

        [DataMember]
        public List<GetAllShiftUser_PlaceResult> wLst { get; set; }
    }
}