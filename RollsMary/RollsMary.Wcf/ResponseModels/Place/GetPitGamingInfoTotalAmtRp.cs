using RollsMary.Data.DataContext.SUNERP.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetPitGamingInfoTotalAmtRp : BaseRp {
        [DataMember]
        public GetPitGamingInfoTotalAmtResult wResult { get; set; }
    }
}