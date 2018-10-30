using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Report {

    [DataContract]
    public class GetRoveIdentity_ByTranNoRt : BaseListRt {

        [DataMember]
        public string pTranNo { get; set; }

    }
}