using RollsMary.Data.DataContext.MarkerContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetIOUPenaltyGenInfoRp : BaseListRp{
        [DataMember]
        public GetIOUPenaltyGenInfoResult wData {get;set;}
    }
}