using System.Runtime.Serialization;
using RollsMary.Data.DataContext.MarkerContext;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetIOUTran_ByRowIDRp : BaseRp {
        [DataMember]
        public GetIOUTran_ByRowIDResult wLst { get; set; }
    }
}