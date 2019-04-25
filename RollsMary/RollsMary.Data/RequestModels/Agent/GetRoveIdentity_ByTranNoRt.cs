using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetRoveIdentity_ByTranNoRt : BaseListRt {

        [DataMember]
        public string pTranNo { get; set; }

    }
}