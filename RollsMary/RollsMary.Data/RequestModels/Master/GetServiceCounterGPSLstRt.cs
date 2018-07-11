using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetServiceCounterGPSLstRt : BaseListRt {

        [DataMember]
        public long pServiceCounterRid { get; set; }

    }
}