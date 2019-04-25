
using RollsMary.Data.DataContext.PlaceContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetCustWinLossTran_MDAgentTypeRp : BaseListRp {

        [DataMember]
        public GetCustWinLossTran_MDAgentTypeResult wData { get; set; }
    }
}