using RollsMary.Data.DataContext.PlaceContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetCustWinLossReadingInfoRp : BaseListRp {
        [DataMember]
        public GetCustWinLossReadingInfoResult wLst { get; set; }
    }
}