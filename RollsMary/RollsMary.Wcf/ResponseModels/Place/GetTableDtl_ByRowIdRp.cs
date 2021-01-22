using RollsMary.Data.DataContext.PlaceContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetTableDtl_ByRowIdRp : BaseRp {

        [DataMember]
        public GetTableDtl_ByRowIdResult wResult { get; set; }
    }
}