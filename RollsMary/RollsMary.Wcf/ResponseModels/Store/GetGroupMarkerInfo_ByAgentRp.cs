using RollsMary.Data.DataContext.StoreContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {

    [DataContract]
    public class GetGroupMarkerInfo_ByAgentRp : BaseRp {

        [DataMember]
        public GetGroupMarkerInfo_ByAgentResult wRtn { get; set; }
    }
}