using RollsMary.Data.DataContext.MarkerContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {

    [DataContract]
    public class GetCheckAgentCreditExpiryDateRp : BaseRp {

        [DataMember]
        public GetCheckAgentCreditExpiryDateResult wResult { get; set; }
    }
}