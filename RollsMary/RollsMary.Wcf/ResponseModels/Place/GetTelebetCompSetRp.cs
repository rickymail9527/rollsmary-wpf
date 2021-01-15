using RollsMary.Data.DataContext.SUNERP.PlaceContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetTelebetCompSetRp : BaseRp {
        [DataMember]
        public GetTelebetCompSet_RollingResult wResult { get; set; }
    }
}