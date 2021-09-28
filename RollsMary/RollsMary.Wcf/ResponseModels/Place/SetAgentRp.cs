using RollsMary.Data.DataContext.PlaceContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class SetAgentRp : BaseRp {

        [DataMember]
        public GetAgent_ByKeyResult wResult { get; set; }
    }
}