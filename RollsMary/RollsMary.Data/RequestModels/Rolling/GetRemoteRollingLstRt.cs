using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetRemoteRollingLstRt : BaseListRt {

        [DataMember]
        public int wCompNo { get; set; }
    }
}