using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetFollowUserByUsrIdRt : BaseListRt {

        [DataMember]
        public string pUsrId { get; set; }
    }
}