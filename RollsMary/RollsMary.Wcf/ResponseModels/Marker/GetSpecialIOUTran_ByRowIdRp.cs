using RollsMary.Data.DataContext.MarkerContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetSpecialIOUTran_ByRowIdRp : BaseListRp{
        [DataMember]
        public GetSpecialIOUTran_ByRowIdResult wLst { get; set; }
    }
}