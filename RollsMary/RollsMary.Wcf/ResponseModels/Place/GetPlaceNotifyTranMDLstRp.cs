using RollsMary.Data.DataContext.PlaceContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetPlaceNotifyTranMDLstRp : BaseListRp {

        [DataMember]
        public List<GetPlaceNotifyTranMDLstResult> wLst { get; set; }
    }
}