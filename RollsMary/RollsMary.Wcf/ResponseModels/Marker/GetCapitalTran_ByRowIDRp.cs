using RollsMary.Data.DataContext.MarkerContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetCapitalTran_ByRowIDRp : BaseListRp {
        [DataMember]
        public GetCapitalTran_ByRowIDResult wResult { get; set; }
    }
}