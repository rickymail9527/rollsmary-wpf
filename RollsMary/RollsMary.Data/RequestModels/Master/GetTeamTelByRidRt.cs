using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master
{

    [DataContract]
    public class GetTeamTelByRidRt : BaseListRt
    {
        [DataMember]
        public long pTeamRid { get; set; }
    }
}
